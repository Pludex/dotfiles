{
  programs.hyprland.settings = {
    animations = {
      curves = {
        springSoft = {
          type = "spring";
          mass = 1.0;
          stiffness = 140.0;
          dampening = 14.0;
        };
        springBouncy = {
          type = "spring";
          mass = 1.0;
          stiffness = 190.0;
          dampening = 11.0;
        };
        springSnappy = {
          type = "spring";
          mass = 1.0;
          stiffness = 260.0;
          dampening = 22.0;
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
        easeInOutSine = {
          type = "bezier";
          points = [
            [
              0.37
              0.0
            ]
            [
              0.63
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
        # Windows
        {
          leaf = "windowsIn";
          enabled = true;
          speed = 7;
          spring = "springBouncy";
          style = "popin 55%";
        }
        {
          leaf = "windowsOut";
          enabled = true;
          speed = 6;
          bezier = "accelIn";
          style = "popin 65%";
        }
        {
          leaf = "windowsMove";
          enabled = true;
          speed = 7;
          spring = "springSoft";
          style = "slide";
        }

        # Fade
        {
          leaf = "fadeIn";
          enabled = true;
          speed = 7;
          bezier = "smoothQuint";
        }
        {
          leaf = "fadeOut";
          enabled = true;
          speed = 6;
          bezier = "accelIn";
        }
        {
          leaf = "fadeSwitch";
          enabled = true;
          speed = 7;
          bezier = "smoothQuint";
        }
        {
          leaf = "fadeShadow";
          enabled = true;
          speed = 8;
          bezier = "smoothQuint";
        }
        {
          leaf = "fadeDim";
          enabled = true;
          speed = 8;
          bezier = "easeInOutSine";
        }
        {
          leaf = "fadeLayersIn";
          enabled = true;
          speed = 7;
          bezier = "smoothQuint";
        }
        {
          leaf = "fadeLayersOut";
          enabled = true;
          speed = 6;
          bezier = "accelIn";
        }

        # Workspaces
        {
          leaf = "workspaces";
          enabled = true;
          speed = 7;
          spring = "springSnappy";
          style = "slidefade 30%";
        }
        {
          leaf = "specialWorkspace";
          enabled = true;
          speed = 7;
          spring = "springBouncy";
          style = "slidefadevert 35%";
        }

        # Borders
        {
          leaf = "border";
          enabled = true;
          speed = 12;
          bezier = "easeInOutSine";
        }
        {
          leaf = "borderangle";
          enabled = true;
          speed = 40;
          bezier = "linear";
          style = "loop";
        }

        # Layers
        {
          leaf = "layersIn";
          enabled = true;
          speed = 7;
          spring = "springBouncy";
          style = "popin 65%";
        }
        {
          leaf = "layersOut";
          enabled = true;
          speed = 6;
          bezier = "accelIn";
          style = "popin 80%";
        }

        {
          leaf = "monitorAdded";
          enabled = true;
          speed = 8;
          bezier = "smoothQuint";
        }
        {
          leaf = "zoomFactor";
          enabled = true;
          speed = 7;
          bezier = "smoothQuint";
        }
      ];
    };

    decoration = {
      wobble.enabled = true;
      motion_blur.enabled = true;
    };

    misc = {
      animate_mouse_windowdragging = true;
      animate_manual_resizes = true;
    };
  };
}
