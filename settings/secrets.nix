{ config, ... }:
{
  base.pure = {
    age = {
      publicKey = "age1mwp4mujj0cq40sc4yn33el4lxaap86wlrxzhyf73h7ecsm0gx5yqas8pf0";
      privateKeyPath = "${config.paths.abs.secrets}/dotfiles.age-key.txt";
      defaultFile = "${config.paths.secretsEnc}/main.enc.yaml";

      ci = {
        publicKey = "age1m077twwycmrey02um3n9pu3qd0ngpg8z8k9jv5y78cpdr485c37sfpayj4";
        privateKeyEnv = "CI_AGE_KEY";
        defaultFile = "${config.paths.secretsEnc}/ci.enc.yaml";
      };
    };

    ssh = {
      pub = builtins.readFile "${config.paths.secrets}/ssh.pub";
      privateKeyPath = "${config.paths.abs.home}/.ssh/id_ed25519";
    };

    cachix = {
      main = {
        name = "pludex";
        publicKeys = [
          "pludex.cachix.org-1:CHPuiCwe8ATtUbq20FRCTt9mCuo5ieTwqSLcpODkL/Q="
        ];
      };

      nixvim = {
        name = "nixvim-pludex";
        publicKeys = [
          "nixvim-pludex.cachix.org-1:J3eXLKSlnee3m/2fdEu8mcUU1ldZbfBk0f82TpzZf24="
        ];
      };
    };

    binary-cache = {
      "https://nix-community.cachix.org" =
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
      "https://pludex.cachix.org" = "pludex.cachix.org-1:CHPuiCwe8ATtUbq20FRCTt9mCuo5ieTwqSLcpODkL/Q=";
      "https://nixvim-pludex.cachix.org" =
        "nixvim-pludex.cachix.org-1:J3eXLKSlnee3m/2fdEu8mcUU1ldZbfBk0f82TpzZf24=";
      "https://hyprland.cachix.org" =
        "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=";
      "https://niri-epireyn.cachix.org" =
        "niri-epireyn.cachix.org-1:tlVyFN7CtsDT+ZcLPS+ekFWeT1X6X4OqvWqbBMyIzFA=";
      "https://walker.cachix.org" = "walker.cachix.org-1:fG8q+uAaMqhsMxWjwvk0IMb4mFPFLqHjuvfwQxE4oJM=";
      "https://walker-git.cachix.org" =
        "walker-git.cachix.org-1:vmC0ocfPWh0S/vRAQGtChuiZBTAe4wiKDeyyXM0/7pM=";
      "https://doom-emacs-unstraightened.cachix.org" =
        "doom-emacs-unstraightened.cachix.org-1:O5oOlRPnmQEvVaFyuMTmthCEooHbrg54WgSLR07tmg4=";
    };
  };
}
