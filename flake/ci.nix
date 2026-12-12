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
  binaryCaches = config.pureBase.binary-cache;

  cacheSubstituters = lib.concatStringsSep " " (builtins.attrNames binaryCaches);
  cacheKeys = lib.concatStringsSep " " (builtins.attrValues binaryCaches);

  cacheOptionFlags = [
    "--option"
    "extra-substituters"
    cacheSubstituters
    "--option"
    "extra-trusted-public-keys"
    cacheKeys
  ];

  cacheFlagsStr = lib.escapeShellArgs cacheOptionFlags;

  cacheBanner = name: ''
    printf '[${name}] extra-substituters: %s\n' ${lib.escapeShellArg cacheSubstituters} >&2
    printf '[${name}] extra-trusted-public-keys: %s\n' ${lib.escapeShellArg cacheKeys} >&2
    printf '[${name}] nix: %s\n' "$(nix --version)" >&2
  '';

  tokenEnv = id: "CACHIX_AUTH_TOKEN_" + lib.toUpper (lib.replaceStrings [ "-" ] [ "_" ] id);

  matchesFn = ''
    matches() {
      local candidate=$1 pattern
      if (( ''${#filters[@]} == 0 )); then
        return 0
      fi
      for pattern in "''${filters[@]}"; do
        # shellcheck disable=SC2254
        case $candidate in
          $pattern) return 0 ;;
        esac
      done
      return 1
    }
  '';
in
{
  imports = [
    (flake-parts-lib.mkTransposedPerSystemModule {
      name = "ci";
      option = mkOption {
        type = types.attrsOf types.package;
        default = { };
        description = "CI scripts (`check`, `build`, `nixos-build`, `update`, `list`), also exposed as `apps.ci-*`.";
      };
      file = ./ci.nix;
    })
  ];

  options.ciSettings = {
    check.commands = mkOption {
      type = types.listOf types.str;
      default = [
        "nix flake check --keep-going --accept-flake-config ${cacheFlagsStr}"
      ];
      description = "Shell commands run by `ci-check`, in order.";
    };

    build.nixFlags = mkOption {
      type = types.listOf types.str;
      default = cacheOptionFlags ++ [ "--accept-flake-config" ];
      description = "Extra flags passed to the `nix eval` and `nix build` calls made by `ci-build`.";
    };

    nixosBuild = {
      defaultConfig = mkOption {
        type = types.str;
        default = "ci";
        description = "Name of `nixosConfigurations.<name>` built by `ci-nixos-build` when no `--config` is given.";
      };

      nixFlags = mkOption {
        type = types.listOf types.str;
        default = cacheOptionFlags ++ [ "--accept-flake-config" ];
        description = "Extra flags passed to the `nix build` call made by `ci-nixos-build`.";
      };

      cachix = mkOption {
        type = types.nullOr types.str;
        default = "main";
        example = "main";
        description = "Id of an entry in `pureBase.cachix` that `ci-nixos-build` pushes the built system to. null disables pushing.";
      };
    };
  };

  config.perSystem =
    { config, base, ... }:
    let
      inherit (base) pkgs;
      system = pkgs.stdenv.hostPlatform.system;
      groups = config.myPkgsCiGroups;
      ciAge = age.ci;

      nixosCacheId = if settings.nixosBuild.cachix == null then "" else settings.nixosBuild.cachix;
      nixosCacheName = if nixosCacheId == "" then "" else cachixCfg.${nixosCacheId}.name;
      nixosTokenVar = if nixosCacheId == "" then "" else tokenEnv nixosCacheId;

      manifest = pkgs.writeText "ci-build-manifest.json" (
        builtins.toJSON (
          lib.mapAttrs (id: pkgNames: {
            name = cachixCfg.${id}.name;
            tokenEnv = tokenEnv id;
            packages = pkgNames;
          }) groups
        )
      );
    in
    {
      ci = {
        check = pkgs.writeShellApplication {
          name = "ci-check";
          runtimeInputs = [ pkgs.nix ];
          text = lib.concatStringsSep "\n" ([ (cacheBanner "ci-check") ] ++ settings.check.commands);
        };

        list = pkgs.writeShellApplication {
          name = "ci-list";
          runtimeInputs = [ pkgs.jq ];
          text = ''
            jq -r 'to_entries[] | "\(.value.name):", (.value.packages[] | "  " + .)' ${manifest}
          '';
        };

        build = pkgs.writeShellApplication {
          name = "ci-build";
          runtimeInputs = [
            pkgs.nix
            pkgs.cachix
            pkgs.sops
            pkgs.jq
            pkgs.curl
            pkgs.coreutils
          ];
          text = ''
            # shellcheck disable=SC2016,SC2254
            manifest=${manifest}
            system=${lib.escapeShellArg system}
            nix_flags=(${lib.escapeShellArgs settings.build.nixFlags})
            binary_caches=(${lib.escapeShellArgs (builtins.attrNames binaryCaches)})
            push_mode=''${CI_PUSH:-auto}
            dry_run=0
            filters=()

            ${matchesFn}

            ${cacheBanner "ci-build"}

            for arg in "$@"; do
              case $arg in
                --dry-run) dry_run=1 ;;
                --push) push_mode=1 ;;
                --no-push) push_mode=0 ;;
                -h | --help)
                  echo "usage: ci-build [--dry-run] [--push | --no-push] [name-glob...]"
                  echo "env: CI_PUSH=auto|1|0 (auto: push unless pull_request, skip if no token)"
                  echo "builds all ciPackages; only packages in a cache group are pushed"
                  exit 0
                  ;;
                -*)
                  echo "unknown option: $arg" >&2
                  exit 2
                  ;;
                *) filters+=("$arg") ;;
              esac
            done

            case $push_mode in
              auto)
                if [ "''${GITHUB_EVENT_NAME:-}" = pull_request ]; then
                  push_mode=0
                else
                  push_mode=try
                fi
                ;;
              1) push_mode=require ;;
              0) ;;
              *)
                echo "invalid push mode: $push_mode" >&2
                exit 2
                ;;
            esac

            echo "[ci-build] system=$system push_mode=$push_mode dry_run=$dry_run filters=''${filters[*]:-*}" >&2

            if [ "$push_mode" != 0 ]; then
              if [ -n "''${${ciAge.privateKeyEnv}:-}" ]; then
                export SOPS_AGE_KEY="''${${ciAge.privateKeyEnv}}"
              elif [ -f ${lib.escapeShellArg age.privateKeyPath} ]; then
                export SOPS_AGE_KEY_FILE=${lib.escapeShellArg age.privateKeyPath}
              fi
            fi

            group_start() {
              if [ -n "''${GITHUB_ACTIONS:-}" ]; then
                echo "::group::$1"
              else
                echo "==> $1"
              fi
            }

            group_end() {
              if [ -n "''${GITHUB_ACTIONS:-}" ]; then
                echo "::endgroup::"
              fi
            }

            get_token() {
              local token
              token=$(printenv "$2" || true)
              if [ -z "$token" ]; then
                token=$(sops decrypt --extract "[\"cachix\"][\"$1\"]" ${lib.escapeShellArg (toString ciAge.defaultFile)} 2>/dev/null || true)
              fi
              printf '%s' "$token"
            }

            is_cached() {
              local own=$1 token=$2 path hash url code found
              local auth=()
              shift 2
              for path in "$@"; do
                hash=$(basename "$path")
                hash=''${hash%%-*}
                found=0
                # Send the token only to the group's own cache, never to third-party caches
                for url in "$own" "''${binary_caches[@]}"; do
                  auth=()
                  if [ "$url" = "$own" ] && [ -n "$token" ]; then
                    auth=(-H "Authorization: Bearer $token")
                  fi
                  code=$(curl --silent --output /dev/null --write-out '%{http_code}' --retry 2 "''${auth[@]}" "$url/$hash.narinfo" || true)
                  if [ "$code" = 200 ]; then
                    found=1
                    break
                  fi
                done
                if [ "$found" != 1 ]; then
                  return 1
                fi
              done
              return 0
            }

            paths_of() {
              jq -r --arg a "$1" '.[$a][]' <<<"$outs"
            }

            print_summary() {
              local item
              echo
              echo "cached: ''${#cached_list[@]}, pushed: ''${#pushed_list[@]}, built only: ''${#built_list[@]}, failed: ''${#failed_list[@]}"
              if [ -n "''${GITHUB_STEP_SUMMARY:-}" ]; then
                {
                  echo "### ci-build"
                  echo "| result | package |"
                  echo "| --- | --- |"
                  for item in "''${cached_list[@]}"; do echo "| cached | $item |"; done
                  for item in "''${pushed_list[@]}"; do echo "| built and pushed | $item |"; done
                  for item in "''${built_list[@]}"; do echo "| built, not pushed | $item |"; done
                  for item in "''${failed_list[@]}"; do echo "| FAILED | $item |"; done
                } >> "$GITHUB_STEP_SUMMARY"
              fi
            }

            cached_list=()
            pushed_list=()
            built_list=()
            failed_list=()

            outs=$(nix eval "''${nix_flags[@]}" --json ".#ciPackages.$system" \
              --apply 'ps: builtins.mapAttrs (_: p: map (o: (builtins.getAttr o p).outPath) p.outputs) ps')

            mapfile -t all_keys < <(jq -r 'keys[]' <<<"$outs")
            echo "[ci-build] ciPackages outputs: ''${#all_keys[@]}" >&2

            mapfile -t grouped_keys < <(jq -r '.[].packages[] | "myPkgs-" + gsub("[.]"; "-")' "$manifest")
            declare -A covered=()
            for key in "''${grouped_keys[@]}"; do
              covered[$key]=1
            done

            mapfile -t ids < <(jq -r 'keys[]' "$manifest")
            for id in "''${ids[@]}"; do
              cache=$(jq -r --arg id "$id" '.[$id].name' "$manifest")
              token_var=$(jq -r --arg id "$id" '.[$id].tokenEnv' "$manifest")
              mapfile -t pkg_names < <(jq -r --arg id "$id" '.[$id].packages[]' "$manifest")
              base="https://$cache.cachix.org"

              token=""
              if [ "$push_mode" != 0 ]; then
                token=$(get_token "$id" "$token_var")
              fi
              token_state="missing"
              if [ -n "$token" ]; then
                token_state="set"
              fi
              echo "[ci-build] cache $cache: base=$base token=$token_state packages=''${#pkg_names[@]}" >&2

              if [ "$push_mode" = require ] && [ -z "$token" ]; then
                echo "missing cachix token for '$id'" >&2
                failed_list+=("cache:$id")
                continue
              fi
              if [ "$push_mode" = try ] && [ -z "$token" ]; then
                echo "::warning::no cachix token for '$id', packages will be built but not pushed"
              fi
              if [ -n "$token" ] && [ -n "''${GITHUB_ACTIONS:-}" ]; then
                echo "::add-mask::$token"
              fi

              todo=()
              for name in "''${pkg_names[@]}"; do
                if ! matches "$name"; then
                  continue
                fi
                mapfile -t paths < <(paths_of "myPkgs-''${name//./-}")
                if is_cached "$base" "$token" "''${paths[@]}"; then
                  cached_list+=("$name")
                else
                  todo+=("$name")
                fi
              done

              echo "[ci-build] cache $cache: ''${#todo[@]} to build" >&2

              if (( ''${#todo[@]} == 0 )); then
                continue
              fi

              if (( dry_run )); then
                echo "would build for $cache: ''${todo[*]}"
                continue
              fi

              installables=()
              for name in "''${todo[@]}"; do
                installables+=(".#ciPackages.$system.myPkgs-''${name//./-}")
              done

              group_start "build for $cache"
              nix build "''${nix_flags[@]}" --keep-going --no-link --print-build-logs "''${installables[@]}" || true
              group_end

              group_built=()
              push_paths=()
              for name in "''${todo[@]}"; do
                mapfile -t paths < <(paths_of "myPkgs-''${name//./-}")
                ok=1
                for p in "''${paths[@]}"; do
                  if [ ! -e "$p" ]; then
                    ok=0
                  fi
                done
                if (( ok )); then
                  group_built+=("$name")
                  push_paths+=("''${paths[@]}")
                else
                  failed_list+=("$name")
                fi
              done

              if (( ''${#push_paths[@]} == 0 )); then
                continue
              fi

              if [ -z "$token" ]; then
                built_list+=("''${group_built[@]}")
              else
                group_start "push to $cache"
                if printf '%s\n' "''${push_paths[@]}" | CACHIX_AUTH_TOKEN="$token" cachix push "$cache"; then
                  pushed_list+=("''${group_built[@]}")
                else
                  failed_list+=("push:$cache")
                fi
                group_end
              fi
            done

            ungrouped=()
            for key in "''${all_keys[@]}"; do
              if [ -z "''${covered[$key]:-}" ] && matches "$key"; then
                ungrouped+=("$key")
              fi
            done

            if (( ''${#ungrouped[@]} > 0 )); then
              echo "[ci-build] ungrouped (not pushed): ''${#ungrouped[@]}" >&2
              if (( dry_run )); then
                echo "would build without push: ''${ungrouped[*]}"
              else
                installables=()
                for key in "''${ungrouped[@]}"; do
                  installables+=(".#ciPackages.$system.$key")
                done

                group_start "build ungrouped"
                nix build "''${nix_flags[@]}" --keep-going --no-link --print-build-logs "''${installables[@]}" || true
                group_end

                for key in "''${ungrouped[@]}"; do
                  mapfile -t paths < <(paths_of "$key")
                  ok=1
                  for p in "''${paths[@]}"; do
                    if [ ! -e "$p" ]; then
                      ok=0
                    fi
                  done
                  if (( ok )); then
                    built_list+=("$key")
                  else
                    failed_list+=("$key")
                  fi
                done
              fi
            fi

            print_summary
            if (( ''${#failed_list[@]} > 0 )); then
              printf 'failed: %s\n' "''${failed_list[@]}" >&2
              exit 1
            fi
          '';
        };

        nixos-build = pkgs.writeShellApplication {
          name = "ci-nixos-build";
          runtimeInputs = [
            pkgs.nix
            pkgs.cachix
            pkgs.sops
            pkgs.curl
            pkgs.coreutils
          ];
          text = ''
            config_name=${lib.escapeShellArg settings.nixosBuild.defaultConfig}
            nix_flags=(${lib.escapeShellArgs settings.nixosBuild.nixFlags})
            cache_id=${lib.escapeShellArg nixosCacheId}
            cache_name=${lib.escapeShellArg nixosCacheName}
            token_var=${lib.escapeShellArg nixosTokenVar}
            push_mode=''${CI_PUSH:-auto}
            dry_run=0

            while [ $# -gt 0 ]; do
              case $1 in
                -c | --config)
                  if [ $# -lt 2 ]; then
                    echo "missing value for $1" >&2
                    exit 2
                  fi
                  config_name=$2
                  shift 2
                  ;;
                --dry-run)
                  dry_run=1
                  shift
                  ;;
                --push)
                  push_mode=1
                  shift
                  ;;
                --no-push)
                  push_mode=0
                  shift
                  ;;
                -h | --help)
                  echo "usage: ci-nixos-build [--config NAME] [--dry-run] [--push | --no-push]"
                  echo "builds nixosConfigurations.NAME (default: ${settings.nixosBuild.defaultConfig})"
                  echo "env: CI_PUSH=auto|1|0 (auto: push unless pull_request, skip if no token)"
                  exit 0
                  ;;
                *)
                  echo "unknown argument: $1" >&2
                  exit 2
                  ;;
              esac
            done

            case $push_mode in
              auto)
                if [ "''${GITHUB_EVENT_NAME:-}" = pull_request ]; then
                  push_mode=0
                else
                  push_mode=try
                fi
                ;;
              1) push_mode=require ;;
              0) ;;
              *)
                echo "invalid push mode: $push_mode" >&2
                exit 2
                ;;
            esac

            if [ -z "$cache_name" ] && [ "$push_mode" = require ]; then
              echo "no cachix cache configured (ciSettings.nixosBuild.cachix), cannot push" >&2
              exit 2
            fi
            if [ -z "$cache_name" ]; then
              push_mode=0
            fi

            installable=".#nixosConfigurations.\"$config_name\".config.system.build.toplevel"

            ${cacheBanner "ci-nixos-build"}
            echo "[ci-nixos-build] config=$config_name installable=$installable push_mode=$push_mode dry_run=$dry_run" >&2

            token=""
            if [ "$push_mode" != 0 ]; then
              if [ -n "''${${ciAge.privateKeyEnv}:-}" ]; then
                export SOPS_AGE_KEY="''${${ciAge.privateKeyEnv}}"
              elif [ -f ${lib.escapeShellArg age.privateKeyPath} ]; then
                export SOPS_AGE_KEY_FILE=${lib.escapeShellArg age.privateKeyPath}
              fi

              token=$(printenv "$token_var" || true)
              if [ -z "$token" ]; then
                token=$(sops decrypt --extract "[\"cachix\"][\"$cache_id\"]" ${lib.escapeShellArg (toString ciAge.defaultFile)} 2>/dev/null || true)
              fi
            fi

            token_state="missing"
            if [ -n "$token" ]; then
              token_state="set"
            fi
            echo "[ci-nixos-build] cache $cache_name: base=https://$cache_name.cachix.org token=$token_state" >&2

            if [ "$push_mode" = require ] && [ -z "$token" ]; then
              echo "missing cachix token for '$cache_id'" >&2
              exit 1
            fi
            if [ "$push_mode" = try ] && [ -z "$token" ]; then
              echo "::warning::no cachix token for '$cache_id', system will be built but not pushed"
              push_mode=0
            fi
            if [ -n "$token" ] && [ -n "''${GITHUB_ACTIONS:-}" ]; then
              echo "::add-mask::$token"
            fi

            if (( dry_run )); then
              nix build "''${nix_flags[@]}" --dry-run "$installable"
              exit 0
            fi

            echo "==> build nixosConfigurations.$config_name" >&2
            out=$(nix build "''${nix_flags[@]}" --no-link --print-build-logs --print-out-paths "$installable")
            echo "[ci-nixos-build] built: $out" >&2

            if [ "$push_mode" = 0 ]; then
              echo "[ci-nixos-build] not pushed" >&2
              echo "$out"
              exit 0
            fi

            echo "==> push to $cache_name" >&2
            printf '%s\n' "$out" | CACHIX_AUTH_TOKEN="$token" cachix push "$cache_name"
            echo "[ci-nixos-build] pushed to $cache_name" >&2
            echo "$out"
          '';
        };

        update = pkgs.writeShellApplication {
          name = "ci-update";
          runtimeInputs = [
            pkgs.nix
            pkgs.git
          ];
          text = ''
            # shellcheck disable=SC2254
            lock=1
            filters=()
            for arg in "$@"; do
              case $arg in
                --no-lock) lock=0 ;;
                -h | --help)
                  echo "usage: ci-update [--no-lock] [name-glob...]"
                  echo "flake.lock is updated only when no name-glob is given"
                  exit 0
                  ;;
                -*)
                  echo "unknown option: $arg" >&2
                  exit 2
                  ;;
                *) filters+=("$arg") ;;
              esac
            done

            ${cacheBanner "ci-update"}
            echo "[ci-update] lock=$lock filters=''${filters[*]:-*}" >&2

            ${lib.optionalString (config.myPkgsUpdateScripts != { }) matchesFn}

            if (( lock )) && (( ''${#filters[@]} == 0 )); then
              nix flake update ${cacheFlagsStr}
            fi

            failed=()
            ${lib.concatStrings (
              lib.mapAttrsToList (name: script: ''
                if matches ${lib.escapeShellArg name}; then
                  echo "==> ${name}"
                  if ! PKG_NAME=${lib.escapeShellArg name} ${lib.getExe script}; then
                    failed+=(${lib.escapeShellArg name})
                  fi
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
          meta.description = "CI ${n} script";
        }
      ) config.ci;
    };
}
