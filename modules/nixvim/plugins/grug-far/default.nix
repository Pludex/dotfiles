let
  openFloat = prefills: {
    __raw = ''
      function()
        -- Match the plugin name registered in lz.n ("grug-far.nvim")
        pcall(function()
          require("lz.n").trigger_load("grug-far.nvim")
        end)

        if not pcall(require, "grug-far") then
          pcall(vim.cmd, "packadd grug-far.nvim")
        end

        local width = math.floor(vim.o.columns * 0.82)
        local height = math.floor(vim.o.lines * 0.82)
        local prefills = ${prefills}
        local buf = vim.api.nvim_create_buf(false, true)
        vim.bo[buf].bufhidden = "wipe"

        local win = vim.api.nvim_open_win(buf, true, {
          relative = "editor",
          width = width,
          height = height,
          row = math.floor((vim.o.lines - height) / 2),
          col = math.floor((vim.o.columns - width) / 2),
          style = "minimal",
          border = "rounded",
          title = " Search & Replace ",
          title_pos = "center",
        })

        vim.wo[win].winblend = 0
        vim.wo[win].winhighlight = table.concat({
          "Normal:GrugFarFloat",
          "NormalFloat:GrugFarFloat",
          "EndOfBuffer:GrugFarFloat",
          "FloatBorder:GrugFarBorder",
          "FloatTitle:GrugFarTitle",
        }, ",")

        require("grug-far").open({
          windowCreationCommand = "enew",
          transient = true,
          prefills = prefills,
        })

        -- Clean up scratch buffer once the floating window closes
        vim.api.nvim_create_autocmd("WinClosed", {
          pattern = tostring(win),
          once = true,
          callback = function()
            if vim.api.nvim_buf_is_valid(buf) then
              pcall(vim.api.nvim_buf_delete, buf, { force = true })
            end
          end,
        })
      end
    '';
  };

  mkGrugMap =
    actionName: desc: icon: extra:
    {
      action = null;
      inherit desc icon;
      managedBy = [
        "plugins"
        "grug-far"
        "settings"
        "keymaps"
        actionName
        "n"
      ];
    }
    // extra;
in
{
  plugins.grug-far = {
    enable = true;

    lazyLoad.settings = {
      cmd = [
        "GrugFar"
      ];
    };

    settings = {
      engine.ripgrep = {
        enable = true;

        placeholders = {
          search.placeholder = "Search pattern...";
          replacement.placeholder = "Replace with...";
        };
      };

      headerMaxWidth = 84;
      minSearchChars = 2;
      debounceMs = 250;
      wrap = true;
      showCompactInputs = false;
      showInputsTopPadding = true;
      showInputsBottomPadding = true;

      icons = {
        enabled = true;
        actionEntryBullet = " ";
        searchInputPrefix = " ";
        replaceInputPrefix = "󰛔 ";
        filesFilterInputPrefix = "󰈲 ";
        pathsInputPrefix = "󰉋 ";
        flagsInputPrefix = "󰐝 ";
        resultsStatusReadyPrefix = "󰄬 ";
        resultsChangeIndicator = "┃";
        resultsAddedIndicator = "┃";
        resultsRemovedIndicator = "┃";
        resultsDiffSeparatorIndicator = "┊";
      };

      resultsHighlight.enabled = true;
      confirmAction = "y";

      history = {
        maxHistoryFiles = 100;
        autoSave = {
          enabled = true;
          onSearch = false;
          onReplace = true;
          onSyncAll = true;
        };
      };

      keymaps = {
        replace = {
          n = "<localleader>r";
        };
        qflist = {
          n = "<localleader>q";
        };
        syncLocations = {
          n = "<localleader>s";
        };
        syncLine = {
          n = "<localleader>l";
        };
        close = {
          n = "q";
        };
        historyOpen = {
          n = "<localleader>h";
        };
        historyAdd = {
          n = "<localleader>a";
        };
        refresh = {
          n = "<localleader>f";
        };
        openLocation = {
          n = "<CR>";
        };
        openNextLocation = {
          n = "<Down>";
        };
        openPrevLocation = {
          n = "<Up>";
        };
        gotoLocation = {
          n = "<localleader>g";
        };
        pickHistoryEntry = {
          n = "<CR>";
        };
        abort = {
          n = "<localleader>b";
        };
        help = {
          n = "g?";
        };
        toggleShowCommand = {
          n = "<localleader>p";
        };
        swapEngine = {
          n = "<localleader>e";
        };
        applyNext = {
          n = "<localleader>n";
        };
        applyPrev = {
          n = "<localleader>N";
        };
        previewLocation = {
          n = "<localleader>i";
        };
      };
    };
  };

  maps.n = {
    "<leader>sr" = {
      desc = "Search and replace in repo";
      icon = " ";
      action = openFloat "{}";
      opts.silent = true;
    };
    "<leader>sb" = {
      desc = "Search and replace in buffer";
      icon = "󰈙 ";
      action = openFloat ''{ paths = vim.fn.expand("%") }'';
      opts.silent = true;
    };

    "<localleader>r" = mkGrugMap "replace" "Replace all matches" "󰛔 " { };
    "<localleader>q" = mkGrugMap "qflist" "Send results to quickfix" "󰁨 " { };
    "<localleader>s" = mkGrugMap "syncLocations" "Sync all locations" "󰓦 " { };
    "<localleader>l" = mkGrugMap "syncLine" "Sync current line" "󰓦 " { };
    "q" = mkGrugMap "close" "Close grug-far window" "󰅖 " { hidden = true; };
    "<localleader>h" = mkGrugMap "historyOpen" "Open search history" "󰋚 " { };
    "<localleader>a" = mkGrugMap "historyAdd" "Add entry to history" "󰐕 " { };
    "<localleader>f" = mkGrugMap "refresh" "Refresh search results" "󰑓 " { };
    "<Down>" = mkGrugMap "openNextLocation" "Open next location" "󰒭 " { hidden = true; };
    "<Up>" = mkGrugMap "openPrevLocation" "Open previous location" "󰒮 " { hidden = true; };
    "<localleader>g" = mkGrugMap "gotoLocation" "Go to location" "󰉍 " { };
    "<localleader>b" = mkGrugMap "abort" "Abort running operation" "󰜺 " { };
    "g?" = mkGrugMap "help" "Show grug-far help" "󰋖 " { };
    "<localleader>p" = mkGrugMap "toggleShowCommand" "Toggle ripgrep command preview" "󰈈 " { };
    "<localleader>e" = mkGrugMap "swapEngine" "Swap search engine" "󰓡 " { };
    "<localleader>n" = mkGrugMap "applyNext" "Apply and jump to next" "󰒭 " { };
    "<localleader>N" = mkGrugMap "applyPrev" "Apply and jump to previous" "󰒮 " { };
    "<localleader>i" = mkGrugMap "previewLocation" "Preview location" "󰍉 " { };
  };

  highlight = {
    GrugFarFloat.bg = "NONE";
    GrugFarBorder.bg = "NONE";
    GrugFarTitle.bg = "NONE";
    GrugFarInputLabel.bg = "NONE";
    GrugFarInputPlaceholder.bg = "NONE";
    GrugFarResultsHeader.bg = "NONE";
    GrugFarResultsPath.bg = "NONE";
    GrugFarResultsMatch.bg = "NONE";
  };
}
