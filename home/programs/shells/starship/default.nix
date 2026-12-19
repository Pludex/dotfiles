{ lib, ... }:
{
  programs.starship = {
    enable = true;
    enableTransience = true;

    settings = {
      add_newline = false;

      format = lib.concatStrings [
        "$directory"
        "$git_branch"
        "$git_status"
        "$git_state"
        "$direnv"
        "$nix_shell"
        "$fill"
        "$cmd_duration"
        "$jobs"
        "$time"
        "$line_break"
        "$character"
      ];

      fill.symbol = " ";

      character = {
        success_symbol = "[ ](bold blue)[ ](bold green)";
        error_symbol = "[ ](bold red)[ ](bold red)";
        vimcmd_symbol = "[ ](bold blue)[ ](bold yellow)";
        vimcmd_replace_one_symbol = "[ ](bold blue)[ ](bold purple)";
        vimcmd_replace_symbol = "[ ](bold blue)[ ](bold purple)";
        vimcmd_visual_symbol = "[ ](bold blue)[ ](bold cyan)";
      };

      directory = {
        style = "bold blue";
        truncation_length = 3;
        truncation_symbol = "…/";
        truncate_to_repo = true;
        read_only = " 󰌾";
        read_only_style = "bold red";
        home_symbol = "󰋜 ~";
        format = "[$path]($style)[$read_only]($read_only_style) ";
      };

      git_branch = {
        symbol = " ";
        style = "bold purple";
        truncation_length = 24;
        truncation_symbol = "…";
        format = "[$symbol$branch(:$remote_branch)]($style) ";
      };

      git_status = {
        style = "bold yellow";
        format = "([$all_status$ahead_behind]($style) )";
        conflicted = "=$count";
        ahead = "⇡$count";
        behind = "⇣$count";
        diverged = "⇕⇡$ahead_count⇣$behind_count";
        untracked = "?$count";
        stashed = "󰏗 $count";
        modified = "!$count";
        staged = "+$count";
        renamed = "»$count";
        deleted = "✘$count";
      };

      git_state = {
        style = "bold red";
        format = "([$state( $progress_current/$progress_total)]($style) )";
      };

      direnv = {
        disabled = false;
        symbol = "󰏗 ";
        style = "bold green";
        allowed_msg = "";
        not_allowed_msg = "denied";
        denied_msg = "denied";
        loaded_msg = "";
        unloaded_msg = "unloaded";
        format = "[$symbol$loaded$allowed]($style) ";
      };

      nix_shell = {
        symbol = " ";
        impure_msg = "impure";
        pure_msg = "pure";
        style = "bold cyan";
        format = "[$symbol$state( \\($name\\))]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        show_milliseconds = false;
        style = "italic yellow";
        format = "[󰔛 $duration]($style) ";
      };

      jobs = {
        symbol = "󰒓 ";
        style = "bold blue";
        number_threshold = 1;
        format = "[$symbol$number]($style) ";
      };

      time = {
        disabled = false;
        time_format = "%H:%M";
        style = "dimmed white";
        format = "[󰥔 $time]($style)";
      };
    };
  };

  stylix.targets.starship.enable = true;
}
