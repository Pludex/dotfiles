{
  lib,
  flake-parts-lib,
  config,
  ...
}:
let
  inherit (lib) mkOption types;

  cachixCfg = config.pureBase.cachix;
  cfg = config.myPkgs;

  validName = s: builtins.match "[A-Za-z_][A-Za-z0-9_'-]*" s != null;

  knownKeys = [
    "package"
    "updateScript"
    "updateRuntimeInputs"
    "ci"
  ];

  leafType = types.oneOf [
    types.path
    types.raw
  ];

  isLeaf = v: types.path.check v || lib.isFunction v;

  # Chuẩn hóa một leaf thành attrset có đủ field, tách phần extra thành passthru.
  build =
    pkgs: name: leaf:
    let
      loaded = if types.path.check leaf then import leaf else leaf;
      raw = if lib.isFunction loaded then loaded pkgs else loaded;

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
              echo "[myPkgs] $PKG_NAME: running ${updateName} in $PWD"
              ${builtins.readFile s}
            '';
          };
    in
    {
      inherit name updateScript;
      cache = spec.ci.cache;
      package = lib.extendDerivation (extras != { }) extras raw.package;
    };

  problems =
    lib.concatMap (name: lib.optional (!(validName name)) "myPkgs.\"${name}\": invalid name") (
      lib.attrNames cfg
    )
    ++ lib.concatMap (
      name:
      let
        leaf = cfg.${name};
      in
      lib.optional (!(isLeaf leaf)) "myPkgs.\"${name}\": must be a path or a function"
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
      type = types.attrsOf leafType;
      default = { };
      description = ''
        Flat package registry, exposed as `pkgs.myPkgs.<name>`.
        Each leaf is a path (a `.nix` file or a directory with `default.nix`) or a
        function `pkgs: { ... }`. The result must have `package`, and may have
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
          // (failOn problems (lib.mapAttrs (name: leaf: (build final name leaf).package) cfg));
      })
    ];

    perSystem =
      { base, ... }:
      let
        pkgs = base.pkgs;

        entries = failOn problems (lib.mapAttrs (name: leaf: build pkgs name leaf) cfg);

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
