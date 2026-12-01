{
  lib,
  flake-parts-lib,
  config,
  ...
}:
let
  inherit (lib) mkOption types;

  settings = config.ciSettings;
  age = config.pureBase.age;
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

  tokenEnv = id: "CACHIX_AUTH_TOKEN_" + lib.toUpper (lib.replaceStrings [ "-" ] [ "_" ] id);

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
    (flake-parts-lib.mkTransposedPerSystemModule {
      name = "ci";
      option = mkOption {
        type = types.attrsOf types.package;
        default = { };
        description = "CI scripts (`check`, `build`, `update`), also exposed as `apps.ci-*`.";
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

    ciSettings.check.commands = mkOption {
      type = types.listOf types.str;
      default = [ "nix flake check --no-build --keep-going" ];
      description = "Shell commands run by `ci-check`, in order.";
    };

    perSystem = flake-parts-lib.mkPerSystemOption (
      { ... }:
      {
        options.myPkgsUpdateScripts = mkOption {
          type = types.attrsOf types.package;
          default = { };
          description = "Update scripts of `myPkgs` entries, keyed by their dotted name.";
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
      { config, base, ... }:
      let
        pkgs = base.pkgs;
        system = pkgs.stdenv.hostPlatform.system;

        entries = validated (
          lib.mapAttrs' (
            name: spec:
            lib.nameValuePair (flatKey name) {
              inherit spec;
              pkg = lib.attrByPath (segsOf name) null base.myPkgs;
            }
          ) cfg
        );
        derivations = lib.filterAttrs (_: e: lib.isDerivation e.pkg) entries;

        buildable = lib.filterAttrs (
          _: e: e.spec.ci.cache != null && lib.meta.availableOn pkgs.stdenv.hostPlatform e.pkg
        ) derivations;

        # cache id -> list of flake installables pushed to it
        groups = lib.mapAttrs (_: map (x: ".#ciPackages.${system}.myPkgs-${x.name}")) (
          lib.groupBy (x: x.cache) (
            lib.mapAttrsToList (name: e: {
              inherit name;
              cache = e.spec.ci.cache;
            }) buildable
          )
        );

        ciAge = age.ci;

        pushGroup = id: installables: ''
          echo "==> cachix ${id}"
          token="''${${tokenEnv id}:-}"
          if [ -z "$token" ]; then
            token=$(sops decrypt --extract '["cachix"]["${id}"]' ${lib.escapeShellArg (toString ciAge.defaultFile)})
          fi
          echo "::add-mask::$token"

          targets=()
          for attr in ${lib.escapeShellArgs installables}; do
            out=$(nix eval --raw "$attr.outPath")
            if nix path-info --store ${lib.escapeShellArg "https://${cachixCfg.${id}.name}.cachix.org"} "$out" >/dev/null 2>&1; then
              echo "cached, skip: $attr"
            else
              targets+=("$attr")
            fi
          done

          if (( ''${#targets[@]} > 0 )); then
            if ! nix build --keep-going --no-link --print-build-logs --print-out-paths "''${targets[@]}" \
              | CACHIX_AUTH_TOKEN="$token" cachix push ${lib.escapeShellArg cachixCfg.${id}.name}; then
              failed+=(${lib.escapeShellArg id})
            fi
          fi
        '';
      in
      {
        legacyPackages = pkgs;
        packages = lib.mapAttrs (_: e: e.pkg) derivations;

        ciPackages = lib.mapAttrs' (n: e: lib.nameValuePair "myPkgs-${n}" e.pkg) buildable;

        myPkgsUpdateScripts = lib.mapAttrs (
          _: spec: resolve pkgs.callPackage spec.updateScript spec.extraArgs
        ) (lib.filterAttrs (_: s: s.updateScript != null) cfg);

        ci = {
          check = pkgs.writeShellApplication {
            name = "ci-check";
            runtimeInputs = [ pkgs.nix ];
            text = lib.concatStringsSep "\n" settings.check.commands;
          };

          build = pkgs.writeShellApplication {
            name = "ci-build";
            runtimeInputs = [
              pkgs.nix
              pkgs.cachix
              pkgs.sops
            ];
            text =
              if groups == { } then
                "echo 'nothing to build'"
              else
                ''
                  if [ -n "''${${ciAge.privateKeyEnv}:-}" ]; then
                    export SOPS_AGE_KEY="''${${ciAge.privateKeyEnv}}"
                  elif [ -f ${lib.escapeShellArg age.privateKeyPath} ]; then
                    export SOPS_AGE_KEY_FILE=${lib.escapeShellArg age.privateKeyPath}
                  fi

                  failed=()
                  ${lib.concatStrings (lib.mapAttrsToList pushGroup groups)}
                  if (( ''${#failed[@]} > 0 )); then
                    printf 'build/push failed: %s\n' "''${failed[@]}" >&2
                    exit 1
                  fi
                '';
          };

          update = pkgs.writeShellApplication {
            name = "ci-update";
            runtimeInputs = [
              pkgs.nix
              pkgs.git
            ];
            text = ''
              nix flake update
              failed=()
              ${lib.concatStrings (
                lib.mapAttrsToList (name: script: ''
                  echo "==> ${name}"
                  if ! PKG_NAME=${lib.escapeShellArg name} ${lib.getExe script}; then
                    failed+=(${lib.escapeShellArg name})
                  fi
                '') config.myPkgsUpdateScripts
              )}
              if (( ''${#failed[@]} > 0 )); then
                printf 'update failed: %s\n' "''${failed[@]}" >&2
                exit 1
              fi
            '';
          };
        };

        apps = lib.mapAttrs' (
          n: p:
          lib.nameValuePair "ci-${n}" {
            type = "app";
            program = lib.getExe p;
          }
        ) config.ci;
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
