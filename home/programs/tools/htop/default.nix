{ config, pkgs, ... }:

{
  programs.htop = {
    enable = true;
    package = pkgs.htop;

    settings = {
      color_scheme = 0;
      enable_mouse = true;
      header_layout = "two_50_50";
      delay = 15;

      hide_kernel_threads = true;
      hide_userland_threads = false;
      shadow_other_users = true;
      highlight_threads = true;
      highlight_megabytes = true;
      highlight_base_name = true;
      show_program_path = false;
      show_merged_command = false;

      tree_view = true;
      tree_view_always_by_pid = false;
      sort_key = 46;
      sort_direction = -1;

      fields = with config.lib.htop.fields; [
        PID
        USER
        PRIORITY
        NICE
        M_SIZE
        M_RESIDENT
        STATE
        PERCENT_CPU
        PERCENT_MEM
        TIME
        COMM
      ];

      # 1 = Bar, 2 = Text, 3 = Graph (matches htoprc meter modes)
      left_meters = [
        "LeftCPUs2"
        "Memory"
        "Swap"
      ];
      left_meter_modes = [
        1
        1
        1
      ];

      right_meters = [
        "RightCPUs2"
        "LoadAverage"
        "Uptime"
        "Tasks"
      ];
      right_meter_modes = [
        1
        2
        2
        2
      ];
    };
  };
}
