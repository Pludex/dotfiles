{
  lib,
  flake-parts-lib,
  config,
  inputs,
  ...
}:
let
  inherit (lib) mkOption types;

  cachixCfg = config.pureBase.cachix;
  cfg = config.myPkgs;
  root = toString inputs.self.outPath;

  knownKeys = [
    "package"
    "updateScript"
    "updateRuntimeInputs"
    "ci"
  ];

  validName = s: builtins.match "[A-Za-z_][A-Za-z0-9_'-]*" s != null;

  isLeaf =
    v: builtins.isPath v || lib.isFunction v || lib.isDerivation v || (lib.isAttrs v && v ? package);

  normRel = p: lib.removeSuffix "/" (lib.removePrefix "/" p);

  # Directory of a path leaf, relative to the pkgs directory.
  # "" means the leaf sits directly in pkgs. null means it is outside pkgs or missing.
  # pathExists guards readFileType, which fails on paths not tracked by git.
  subDirOf =
    pkgsRel: leaf:
    if pkgsRel == null || !(builtins.isPath leaf) || !(builtins.pathExists leaf) then
      null
    else
      let
        pkgsAbs = "${root}/${normRel pkgsRel}";
        s = toString leaf;
        dir = if builtins.readFileType leaf == "directory" then s else dirOf s;
      in
      if dir == pkgsAbs then
        ""
      else if lib.hasPrefix (pkgsAbs + "/") dir then
        lib.removePrefix (pkgsAbs + "/") dir
      else
        null;

  # Normalize any leaf into an attrs with a `package` field.
  load =
    pkgs: name: leaf:
    let
      v =
        if builtins.isPath leaf then
          let
            f = import leaf;
          in
          if lib.isFunction f && lib.functionArgs f == { } then f pkgs else pkgs.callPackage leaf { }
        else if lib.isFunction leaf then
          leaf pkgs
        else
          leaf;

      describe = if builtins.isPath leaf then "path ${toString leaf}" else "value";

      keys = if lib.isAttrs v then builtins.attrNames v else [ ];
    in
    if lib.isDerivation v then
      { package = v; }
    else if lib.isAttrs v && v ? package then
      v
    else
      throw ''
        myPkgs.${name} (${describe}) must evaluate to a derivation or an attrs with a `package` field.
        Got ${builtins.typeOf v} with keys: [ ${lib.concatStringsSep ", " keys} ]
      '';

  build =
    pkgs: pkgsRel: name: leaf:
    let
      sub = subDirOf pkgsRel leaf;
      pkgDirRel =
        if sub == null then
          null
        else if sub == "" then
          normRel pkgsRel
        else
          "${normRel pkgsRel}/${sub}";

      raw = load pkgs name leaf;

      spec = {
        updateScript = null;
        updateRuntimeInputs = [ ];
      }
      // raw
      // {
        ci = {
          cache = "main";
        }
        // (raw.ci or { });
      };

      extras = removeAttrs raw knownKeys;
      updateName = "update-${name}";

      updateScript =
        let
          s = spec.updateScript;
        in
        if s == null then
          null
        else if lib.isDerivation s then
          s
        else
          pkgs.writeShellApplication {
            name = updateName;
            runtimeInputs = spec.updateRuntimeInputs;
            text = ''
              export REPO_ROOT="$PWD"
              export PKG_NAME=${lib.escapeShellArg name}
              ${lib.optionalString (pkgDirRel != null) ''
                export PKG_DIR="$PWD/"${lib.escapeShellArg pkgDirRel}
              ''}
              echo "[myPkgs] $PKG_NAME: running ${updateName} in $PWD"
              ${builtins.readFile s}
            '';
          };
    in
    {
      inherit name updateScript;
      cache = spec.ci.cache;
      package = lib.extendDerivation true extras spec.package;
    };

  problems = lib.concatMap (
    name:
    let
      leaf = cfg.${name};
    in
    lib.optional (!(validName name)) "myPkgs.\"${name}\": invalid name"
    ++ lib.optional (
      !(isLeaf leaf)
    ) "myPkgs.\"${name}\": must be a path, a function, a derivation, or an attrs with a `package` field"
    ++
      lib.optional (builtins.isPath leaf && !(builtins.pathExists leaf))
        "myPkgs.\"${name}\": path '${toString leaf}' does not exist. Check the spelling, and `git add` it if it is new"
  ) (lib.attrNames cfg);

  failOn =
    errs: v: if errs == [ ] then v else throw ("package.nix:\n" + lib.concatStringsSep "\n" errs);
in
{
  imports = [
    (flake-parts-lib.mkTransposedPerSystemModule {
      name = "ciPackages";
      option = mkOption {
        type = types.attrsOf types.package;
        default = { };
        description = ''
          Packages built by CI and pushed to Cachix. Opt-in registry, distinct from
          `packages`.
        '';
      };
      file = ./package.nix;
    })
  ];

  options = {
    myPkgs = mkOption {
      type = types.attrsOf types.raw;
      default = { };
      description = ''
        Flat package registry, exposed as `pkgs.myPkgs.<name>`.
        Each entry is one of:
        - a path (a `.nix` file or a directory with `default.nix`), called with `callPackage`;
        - a function `pkgs: ...`, called with `pkgs`;
        - a derivation or an attrs with a `package` field.
        A path or function must return a derivation or an attrs with `package`.
        The attrs may also contain `updateScript` (a `.sh` path or a package),
        `updateRuntimeInputs`, `ci.cache`, and extra attributes that become `passthru`.
      '';
    };

    perSystem = flake-parts-lib.mkPerSystemOption (
      { ... }:
      {
        options = {
          myPkgsUpdateScripts = mkOption {
            type = types.attrsOf types.package;
            default = { };
            description = "Update scripts of `myPkgs` entries, keyed by name.";
          };

          myPkgsCiGroups = mkOption {
            type = types.attrsOf (types.listOf types.str);
            default = { };
            description = ''
              Buildable `myPkgs` names on this system, grouped by the `pureBase.cachix`
              key they are pushed to. Consumed by the CI scripts.
            '';
          };
        };
      }
    );
  };

  config = {
    nixpkgs.overlays = [
      (final: prev: {
        myPkgs =
          (prev.myPkgs or { })
          // (failOn problems (lib.mapAttrs (name: leaf: (build final null name leaf).package) cfg));
      })
    ];

    perSystem =
      { base, ... }:
      let
        pkgs = base.pkgs;

        entries = failOn problems (
          lib.mapAttrs (name: leaf: build pkgs base.paths.rela.pkgs name leaf) cfg
        );

        cacheProblems = lib.concatMap (
          e:
          lib.optional (
            e.cache != null && !(cachixCfg ? ${e.cache})
          ) "myPkgs.\"${e.name}\": unknown cache '${e.cache}'"
        ) (lib.attrValues entries);

        checked = failOn cacheProblems entries;

        buildable = lib.filterAttrs (
          _: e: e.cache != null && lib.meta.availableOn pkgs.stdenv.hostPlatform e.package
        ) checked;
      in
      {
        legacyPackages = pkgs;

        packages = lib.mapAttrs (_: e: e.package) checked;

        ciPackages = lib.mapAttrs' (name: e: lib.nameValuePair "myPkgs-${name}" e.package) buildable;

        myPkgsCiGroups = lib.mapAttrs (_: map (x: x.name)) (
          lib.groupBy (x: x.cache) (
            lib.attrValues (lib.mapAttrs (_: e: { inherit (e) name cache; }) buildable)
          )
        );

        myPkgsUpdateScripts = lib.mapAttrs (_: e: e.updateScript) (
          lib.filterAttrs (_: e: e.updateScript != null) checked
        );
      };

    flake.mkPkgsFor =
      args:
      let
        system = args.system or (throw "flake.mkPkgsFor: `system` is required");
        args' = removeAttrs args [ "system" ];
      in
      config.pureBase.builders.mkPkgs {
        inherit system;
        extraArgs = args';
        channelArgs = lib.mapAttrs (_: _: args') (lib.filterAttrs (_: v: v ? src) config.nixpkgs);
      };
  };
}
