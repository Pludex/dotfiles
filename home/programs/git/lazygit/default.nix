{
  programs.lazygit = {
    enable = true;

    settings = {
      notARepository = "skip";
      promptToReturnFromSubprocess = false;

      os = {
        editPreset = "nvim";
      };

      gui = {
        language = "en";
        nerdFontsVersion = "3";
        border = "rounded";
        showFileTree = true;
        showRandomTip = false;
        showCommandLog = true;
        commandLogSize = 10;
        showBottomLine = true;
        showPanelJumps = true;
        expandFocusedSidePanel = true;
        commitLength.show = true;
        statusPanelView = "allBranchesLog";
        showListFooter = true;
        animateExplosion = true;
        spinner = {
          frames = [
            "⠋"
            "⠙"
            "⠹"
            "⠸"
            "⠼"
            "⠴"
            "⠦"
            "⠧"
            "⠇"
            "⠏"
          ];
          rate = 80;
        };
        timeFormat = "02 Jan 06";
        shortTimeFormat = "15:04";
      };

      git = {
        autoFetch = true;
        fetchAll = true;
        overrideGpg = true;
        diffRenderers = [
          {
            colorArg = "always";
            command = "delta --dark --paging=never --line-numbers --side-by-side --true-color=always --hunk-header-style=omit";
          }
        ];
        log = {
          order = "topo-order";
          showGraph = "always";
          showWholeGraph = true;
        };
      };
    };
  };

  stylix.targets.lazygit.enable = true;
}
