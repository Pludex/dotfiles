{ lib, ... }:
let
  toggleMap = desc: icon: action: {
    inherit action desc icon;
    opts = {
      silent = true;
    };
  };
in
{
  plugins.auto-save = {
    enable = true;

    settings = {
      enabled = true;

      trigger_events = {
        immediate_save = [
          "BufLeave"
          "FocusLost"
        ];
        defer_save = [
          "InsertLeave"
          "TextChanged"
        ];
        cancel_defer = [ "InsertEnter" ];
      };
      debounce_delay = 1000;
    };
  };

  maps.n = {
    "<leader>u" = {
      action = null;
      desc = "UI / Toggles";
      icon = "󰔡 ";
    };
    "<leader>us" = toggleMap "Toggle auto-save" "󰆓 " "<cmd>ASToggle<CR>";
  };
}
