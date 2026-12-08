{ ... }:
{
  programs.hyprland.settings.animations = {
    curves = {
      snappyOut = {
        type = "bezier";
        points = [
          [
            0.16
            1.0
          ]
          [
            0.3
            1.0
          ]
        ];
      };
      smoothQuint = {
        type = "bezier";
        points = [
          [
            0.22
            1.0
          ]
          [
            0.36
            1.0
          ]
        ];
      };
      dragGlide = {
        type = "bezier";
        points = [
          [
            0.18
            0.96
          ]
          [
            0.28
            1.0
          ]
        ];
      };
      overshoot = {
        type = "bezier";
        points = [
          [
            0.34
            1.36
          ]
          [
            0.64
            1.0
          ]
        ];
      };
      accelIn = {
        type = "bezier";
        points = [
          [
            0.32
            0.0
          ]
          [
            0.67
            0.0
          ]
        ];
      };
      linear = {
        type = "bezier";
        points = [
          [
            0.0
            0.0
          ]
          [
            1.0
            1.0
          ]
        ];
      };
    };

    entries = [
      # Windows open/close/move/drag/resize
      {
        leaf = "windowsIn";
        enabled = true;
        speed = 5;
        bezier = "overshoot";
        style = "popin 78%";
      }
      {
        leaf = "windowsOut";
        enabled = true;
        speed = 4;
        bezier = "accelIn";
        style = "popin 86%";
      }
      {
        leaf = "windowsMove";
        enabled = true;
        speed = 7;
        bezier = "dragGlide";
        style = "slide";
      }

      # Fade & shadow
      {
        leaf = "fadeIn";
        enabled = true;
        speed = 5;
        bezier = "smoothQuint";
      }
      {
        leaf = "fadeOut";
        enabled = true;
        speed = 4;
        bezier = "accelIn";
      }
      {
        leaf = "fadeSwitch";
        enabled = true;
        speed = 5;
        bezier = "smoothQuint";
      }
      {
        leaf = "fadeShadow";
        enabled = true;
        speed = 5;
        bezier = "smoothQuint";
      }
      {
        leaf = "fadeDim";
        enabled = true;
        speed = 6;
        bezier = "smoothQuint";
      }
      {
        leaf = "fadeLayersIn";
        enabled = true;
        speed = 5;
        bezier = "snappyOut";
      }
      {
        leaf = "fadeLayersOut";
        enabled = true;
        speed = 4;
        bezier = "accelIn";
      }

      # Workspaces
      {
        leaf = "workspaces";
        enabled = true;
        speed = 5;
        bezier = "snappyOut";
        style = "slidefade 20%";
      }
      {
        leaf = "specialWorkspace";
        enabled = true;
        speed = 5;
        bezier = "snappyOut";
        style = "slidefadevert 25%";
      }

      # Borders
      {
        leaf = "border";
        enabled = true;
        speed = 10;
        bezier = "smoothQuint";
      }
      {
        leaf = "borderangle";
        enabled = true;
        speed = 24;
        bezier = "linear";
        style = "loop";
      }

      # Layers
      {
        leaf = "layersIn";
        enabled = true;
        speed = 5;
        bezier = "overshoot";
        style = "popin 85%";
      }
      {
        leaf = "layersOut";
        enabled = true;
        speed = 4;
        bezier = "accelIn";
        style = "popin 90%";
      }
    ];
  };
}
