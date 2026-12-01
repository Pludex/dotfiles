{
  lib,
  flake-parts-lib,
  config,
  ...
}:
let
  inherit (lib) mkOption types;

  cachixCfg = config.pureBase.cachix;

  sourceType = lib.mkOptionType {
    name = "packageSource";
    description = "path, function or attribute set";
    descriptionClass = "noun";
    check = x: lib.isFunction x || builtins.isAttrs x || types.path.check x;
    merge = lib.mergeEqualOption;
  };

  pkgSpecType = types.submodule {
    options = {
      path = mkOption {
        type = sourceType;
        description = ''
          File or function passed to `callPackage`, or an attribute set used as-is
          (`extraArgs` is ignored in that case).
        '';
      };

      extraArgs = mkOption {
        type = types.attrsOf types.raw;
        default = { };
        description = "Additional arguments forwarded to `callPackage`.";
      };

      ci.cache = mkOption {
        type = types.nullOr types.str;
        default = "main";
        description = ''
          Key of `pureBase.cachix` this package is pushed to by CI.
          `null` excludes it from `ciPackages`.
        '';
      };

      updateScript = mkOption {
        type = types.nullOr sourceType;
        default = null;
        description = ''
          Package providing the update script (same forms as `path`). It must set
          `meta.mainProgram`. It runs from the repo root with `PKG_NAME` set.
        '';
      };
    };
  };

  cfg = config.myPkgs;
  names = lib.attrNames cfg;
  segsOf = lib.splitString ".";
  flatKey = name: lib.concatStringsSep "-" (segsOf name);

  resolve =
    callPackage: src: extraArgs:
    if builtins.isAttrs src then src else callPackage src extraArgs;

  validSeg = s: builtins.match "[A-Za-z_][A-Za-z0-9_'-]*" s != null;

  problems =
    lib.concatMap (
      name:
      let
        segs = segsOf name;
      in
      lib.optional (!(lib.all validSeg segs)) "myPkgs.\"${name}\": invalid path segment"
      ++ lib.concatMap (
        n:
        let
          prefix = lib.concatStringsSep "." (lib.take n segs);
        in
        lib.optional (builtins.hasAttr prefix cfg) "myPkgs.\"${prefix}\" is both a package and a namespace of \"${name}\""
      ) (lib.range 1 (lib.length segs - 1))
    ) names
    ++ lib.concatMap (
      name:
      let
        c = cfg.${name}.ci.cache;
      in
      lib.optional (c != null && !(cachixCfg ? ${c})) "myPkgs.\"${name}\": unknown cache '${c}'"
    ) names
    ++ lib.concatLists (
      lib.mapAttrsToList (
        flat: ns:
        lib.optional (
          lib.length ns > 1
        ) "flat key '${flat}' is produced by: ${lib.concatStringsSep ", " ns}"
      ) (lib.groupBy flatKey names)
    );

  validated =
    v: if problems == [ ] then v else throw ("package.nix:\n" + lib.concatStringsSep "\n" problems);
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
          `packages`. Always flat.
        '';
      };
      file = ./package.nix;
    })
  ];

  options = {
    myPkgs = mkOption {
      type = types.attrsOf pkgSpecType;
      default = { };
      description = ''
        Package registry. Each key is the dotted path under `pkgs.myPkgs`
        (e.g. `"vimPlugins.foo"`), so equal names in different namespaces are distinct.
      '';
    };

    perSystem = flake-parts-lib.mkPerSystemOption (
      { ... }:
      {
        options = {
          myPkgsUpdateScripts = mkOption {
            type = types.attrsOf types.package;
            default = { };
            description = "Update scripts of `myPkgs` entries, keyed by their dotted name.";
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
      (
        final: prev:
        let
          built = lib.mapAttrs (_: spec: resolve final.callPackage spec.path spec.extraArgs) cfg;
          tree = lib.foldl' lib.recursiveUpdate { } (
            lib.mapAttrsToList (name: v: lib.setAttrByPath (segsOf name) v) built
          );
        in
        {
          myPkgs = lib.recursiveUpdateUntil (
            _: l: r:
            lib.isDerivation l || lib.isDerivation r || !(lib.isAttrs l && lib.isAttrs r)
          ) (prev.myPkgs or { }) (validated tree);
        }
      )
    ];

    perSystem =
      { base, ... }:
      let
        pkgs = base.pkgs;

        entries = validated (
          lib.mapAttrs' (
            name: spec:
            lib.nameValuePair (flatKey name) {
              inherit name spec;
              pkg = lib.attrByPath (segsOf name) null base.myPkgs;
            }
          ) cfg
        );
        derivations = lib.filterAttrs (_: e: lib.isDerivation e.pkg) entries;

        buildable = lib.filterAttrs (
          _: e: e.spec.ci.cache != null && lib.meta.availableOn pkgs.stdenv.hostPlatform e.pkg
        ) derivations;
      in
      {
        legacyPackages = pkgs;
        packages = lib.mapAttrs (_: e: e.pkg) derivations;

        ciPackages = lib.mapAttrs' (n: e: lib.nameValuePair "myPkgs-${n}" e.pkg) buildable;

        myPkgsCiGroups = lib.mapAttrs (_: map (x: x.name)) (
          lib.groupBy (x: x.cache) (
            lib.mapAttrsToList (_: e: {
              inherit (e) name;
              cache = e.spec.ci.cache;
            }) buildable
          )
        );

        myPkgsUpdateScripts = lib.mapAttrs (
          _: spec: resolve pkgs.callPackage spec.updateScript spec.extraArgs
        ) (lib.filterAttrs (_: s: s.updateScript != null) cfg);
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
