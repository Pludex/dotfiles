{
  programs.cava = {
    enable = true;

    settings = {
      general = {
        framerate = 60;
        autosens = 1;
        overshoot = 20;
        sensitivity = 100;
        bars = 0;
        bar_width = 2;
        bar_spacing = 1;
        lower_cutoff_freq = 40;
        higher_cutoff_freq = 12000;
        sleep_timer = 5;
      };

      input = {
        method = "pipewire";
        source = "auto";
      };

      output = {
        method = "ncurses";
        channels = "stereo";
        mono_option = "average";
        reverse = 0;
        raw_target = "/dev/stdout";
        data_format = "binary";
        bit_format = "16bit";
        ascii_max_range = 1000;
        bar_delimiter = 59;
        frame_delimiter = 10;
        synchronized_sync = 1;
      };

      color = {
        gradient = 1;
      };

      smoothing = {
        integral = 77;
        monstercat = 1;
        waves = 0;
        gravity = 120;
        ignore = 0;
        noise_reduction = 77;
      };
    };
  };

  stylix.targets.cava.enable = true;
}
