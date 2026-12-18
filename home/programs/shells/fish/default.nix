{ base, pkgs, ... }:
{
  programs.fish = {
    enable = true;

    inherit (base.tools) shellAliases;

    plugins = [
      {
        name = "fzf-fish";
        src = pkgs.fishPlugins.fzf-fish.src;
      }
      {
        name = "autopair";
        src = pkgs.fishPlugins.autopair.src;
      }
      {
        name = "done";
        src = pkgs.fishPlugins.done.src;
      }
      {
        name = "colored-man-pages";
        src = pkgs.fishPlugins.colored-man-pages.src;
      }
      {
        name = "grc";
        src = pkgs.fishPlugins.grc.src;
      }
    ];

    shellInit = ''
      set -g fish_cursor_default block
      set -g fish_cursor_insert line blink
      set -g fish_cursor_replace_one underscore
      set -g fish_cursor_visual block

      set -g fish_color_autosuggestion brblack
      set -g fish_color_command cyan --bold
      set -g fish_color_param magenta
      set -g fish_color_error red --bold
      set -g fish_color_quote yellow
      set -g fish_color_operator green
      set -g fish_color_valid_path --underline

      set -g fzf_preview_dir_cmd eza --all --color=always --icons --group-directories-first
      set -g __done_min_cmd_duration 3000
    '';

    shellInitLast = ''
      set fish_greeting ""
    '';

    functions = {
      clear = "command clear -x $argv";

      clear_push = ''
        printf '\e[3J\e[2J\e[H'
        commandline -f repaint
      '';

      flash_exec = ''
        printf '\e[?5h'
        sleep 0.04
        printf '\e[?5l'
        commandline -f execute
      '';

      take = ''
        mkdir -p $argv[1] && cd $argv[1]
        printf '\e[38;5;14m▸ %s\e[0m\n' (pwd)
      '';

      # Keep cursor shape consistent across subshells and Starship prompts
      fish_mode_prompt = "";
    };
  };

  xdg.configFile."fish/functions/fish_user_key_bindings.fish".text = ''
    function fish_user_key_bindings
      # Completion & autosuggestion
      bind tab accept-autosuggestion
      bind alt-a complete-and-search
      bind alt-c complete

      # History & fuzzy search (atuin / fzf-fish)
      bind ctrl-space _atuin_bind_up
      bind alt-q _fzf_search_directory
      bind alt-g _fzf_search_git_status
      bind alt-p _fzf_search_processes

      # Editing
      bind alt-e undo
      bind alt-r redo
      bind ctrl-backspace backward-kill-word

      # Screen & execution
      bind ctrl-l clear_push
      bind alt-enter flash_exec
    end
  '';

  stylix.targets.fish.enable = true;

  programs.zoxide.enableFishIntegration = true;
  programs.fzf.enableFishIntegration = true;
  programs.starship.enableFishIntegration = true;
  programs.eza.enableFishIntegration = true;
  programs.direnv.enableFishIntegration = true;
  programs.atuin.enableFishIntegration = true;
  programs.lazygit.enableFishIntegration = true;
  programs.nix-index.enableFishIntegration = true;
  programs.kitty.shellIntegration.enableFishIntegration = true;
  programs.tirith.enableFishIntegration = true;
  programs.nix-your-shell.enableFishIntegration = true;
  programs.ghostty.enableFishIntegration = true;
}
