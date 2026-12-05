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
in
{
  plugins.grug-far = {
    enable = true;

    lazyLoad.settings = {
      cmd = [
        "GrugFar"
      ];

      # Declare lazy trigger keys for lz-n metadata
      keys = [
        {
          __unkeyed-1 = "<leader>sr";
          mode = "n";
          desc = "Search and replace in repo";
        }
        {
          __unkeyed-1 = "<leader>sb";
          mode = "n";
          desc = "Search and replace in buffer";
        }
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
          n = "<enter>";
        };
        openNextLocation = {
          n = "<down>";
        };
        openPrevLocation = {
          n = "<up>";
        };
        gotoLocation = {
          n = "<localleader>g";
        };
        pickHistoryEntry = {
          n = "<enter>";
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
    };
    "<leader>sb" = {
      desc = "Search and replace in buffer";
      icon = "󰈙 ";
      action = openFloat ''{ paths = vim.fn.expand("%") }'';
    };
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
