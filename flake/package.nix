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

  pkgType = "myPkg";

  knownKeys = [
    "_type"
    "package"
    "updateScript"
    "updateRuntimeInputs"
    "ci"
  ];

  validName = s: builtins.match "[A-Za-z_][A-Za-z0-9_'-]*" s != null;

  isPkgAttrs = v: lib.isAttrs v && (v._type or null) == pkgType;

  isEntry = v: lib.isPath v || isPkgAttrs v;

  normRel = p: lib.removeSuffix "/" (lib.removePrefix "/" p);

  # Thư mục (tương đối với thư mục pkgs) chứa leaf dạng path.
  # "" nếu leaf nằm ngay trong pkgs, null nếu leaf không nằm trong pkgs hoặc không phải path.
  subDirOf =
    pkgsRel: leaf:
    if pkgsRel == null || !(lib.isPath leaf) then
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

  # Chuẩn hóa một entry thành attrs có _type = "myPkg".
  # Path được gọi bằng callPackage, kết quả là derivation hoặc attrs có _type.
  load =
    pkgs: leaf:
    let
      v = if lib.isPath leaf then pkgs.callPackage leaf { } else leaf;
    in
    if lib.isDerivation v then
      {
        _type = pkgType;
        package = v;
      }
    else if isPkgAttrs v then
      v
    else
      throw "myPkgs entry must evaluate to a derivation or an attrs with _type = \"${pkgType}\"";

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

      raw = load pkgs leaf;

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
      package = lib.extendDerivation true (
        extras
        // {
          inherit updateScript;
          ci = spec.ci;
          cache = spec.ci.cache;
        }
      ) spec.package;
    };

  problems = lib.concatMap (
    name:
    lib.optional (!(validName name)) "myPkgs.\"${name}\": invalid name"
    ++ lib.optional (
      !(isEntry cfg.${name})
    ) "myPkgs.\"${name}\": must be a path or an attrs with _type = \"${pkgType}\""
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
        Each entry is either:
        - a path (a `.nix` file or a directory with `default.nix`), called with
          `callPackage`. It must return a derivation or an attrs with `_type = "myPkg"`.
        - an attrs with `_type = "myPkg"`, containing `package`, and optionally
          `updateScript` (a `.sh` path or a package), `updateRuntimeInputs`, `ci.cache`,
          and any extra attributes, which become `passthru` of the package.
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
