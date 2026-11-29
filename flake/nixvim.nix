{
  lib,
  config,
  inputs,
  flake-parts-lib,
  ...
}:
let
  inherit (lib) mkOption types;
  cfg = config;

  hostOf = c: if c.host == null then null else cfg.builders.host c.host;

  # host is null for host-independent profiles, role is then null and all role flags false
  metaOf =
    profile: c:
    cfg.builders.mkMeta {
      name = profile;
      inherit profile;
      host = hostOf c;
    };

  mkConfig =
    base: profile: c:
    let
      host = hostOf c;
      meta = base.configMeta.nixvim.${profile};
      resolved = cfg.resolve meta;
    in
    inputs.nixvim.lib.evalNixvim {
      extraSpecialArgs = base.extraSpecialArgs // {
        inherit base host meta;
      };
      modules =
        cfg.nixvimModules
        ++ c.extraModules
        ++ cfg.builders.hostModules host "nixvim"
        ++ (resolved.nixvim or [ ])
        ++ [
          # Overlays are baked into base.pkgs
          { nixpkgs.pkgs = base.pkgs; }
          {
            options.startupArgs = mkOption {
              type = types.listOf types.str;
              default = [ ];
              description = "Extra arguments passed to nvim (and neovide) on startup.";
            };
            options.guiFonts = mkOption {
              type = types.listOf types.package;
              default = [ ];
              description = "Font packages bundled into the neovide launcher via a private fontconfig.";
            };
          }
        ];
    };

  # `<profile>` is the plain terminal nvim, `<profile>-g` starts neovide
  # with the same config. Both forward "$@", apply `startupArgs` and use
  # a per-profile data/state dir via NVIM_APPNAME.
  mkPackage =
    {
      profile,
      pkgs,
      nixvimPkg,
      startupArgs ? [ ],
      guiFonts ? [ ],
    }:
    let
      guiName = "${profile}-g";
      appName = lib.escapeShellArg profile;
      nvimArgs = lib.escapeShellArgs startupArgs;
      # neovide forwards everything after `--` to nvim
      guiArgs = lib.optionalString (startupArgs != [ ]) (lib.escapeShellArgs ([ "--" ] ++ startupArgs));

      fontsConf = pkgs.makeFontsConf { fontDirectories = guiFonts; };

      nvim = pkgs.writeShellScript profile ''
        export NVIM_APPNAME=${appName}
        exec ${nixvimPkg}/bin/nvim ${nvimArgs} "$@"
      '';
      gui = pkgs.writeShellScript guiName ''
        export NVIM_APPNAME=${appName}
        export PATH=${nixvimPkg}/bin:$PATH
        ${lib.optionalString (guiFonts != [ ]) "export FONTCONFIG_FILE=${fontsConf}"}
        exec ${pkgs.neovide}/bin/neovide "$@" ${guiArgs}
      '';
    in
    pkgs.runCommand profile { meta.mainProgram = profile; } ''
      mkdir -p $out/bin
      ln -s ${nvim} $out/bin/${profile}
      ln -s ${gui} $out/bin/${guiName}
    '';

  mkNvimPkg =
    { profile, pkgs }:
    pkgs.myPkgs.${profile} or (throw "base.nixvim: no profile '${profile}' in myPkgs");

  # `final` is the overlay fixed-point, so it's safe to use as `pkgs`
  # here even though this overlay is itself part of building that same
  # pkgs set.
  mkMyPkgsOverlay =
    final: prev:
    let
      base = cfg.pureBase.builders.mkBaseFromPkgs { pkgs = final; };
      nixvimConfigs = lib.mapAttrs (profile: c: mkConfig base profile c) cfg.nixvim;
    in
    {
      myPkgs =
        (prev.myPkgs or { })
        // lib.mapAttrs (
          profile: nvimCfg:
          mkPackage {
            inherit profile;
            pkgs = final;
            nixvimPkg = nvimCfg.config.build.package;
            startupArgs = nvimCfg.config.startupArgs;
            guiFonts = nvimCfg.config.guiFonts;
          }
        ) nixvimConfigs;
    };

  configurationType = lib.mkOptionType {
    name = "configuration";
    description = "configuration";
    descriptionClass = "noun";
    merge = lib.options.mergeOneOption;
    check = x: x._type or null == "configuration";
  };
in
{
  imports = [
    # Keeps the flake output shape nixvimConfigurations.<system>.<profile>
    (flake-parts-lib.mkTransposedPerSystemModule {
      name = "nixvimConfigurations";
      option = lib.mkOption {
        type = lib.types.lazyAttrsOf configurationType;
        default = { };
        description = ''
          An attribute set of Nixvim configurations.
        '';
      };
      file = ./nixvim.nix;
    })
  ];

  options = {
    # Modules added to every nixvim configuration
    nixvimModules = mkOption {
      type = types.listOf types.raw;
      default = [ ];
    };

    # Attr name is the profile
    nixvim = mkOption {
      type = types.attrsOf (
        types.submodule {
          options = {
            host = mkOption {
              type = types.nullOr types.str;
              default = null;
              description = "Key in hosts.<name> to use, null when the profile is host-independent";
            };
            extraModules = mkOption {
              type = types.listOf types.raw;
              default = [ ];
            };
          };
        }
      );
      default = { };
    };
  };

  config = {
    builders.mkNvimPkg = mkNvimPkg;
    builders.mkNixvimConfig = mkConfig;

    base.pure.configMeta.nixvim = lib.mapAttrs metaOf cfg.nixvim;

    # Root overlay: shared by every channel, so `pkgs.stable.myPkgs` exists too
    nixpkgs.overlays = [ mkMyPkgsOverlay ];

    perSystem =
      { base, ... }:
      {
        nixvimConfigurations = lib.mapAttrs (profile: c: mkConfig base profile c) cfg.nixvim;
      };
  };
}
