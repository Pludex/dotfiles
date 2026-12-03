{ lib, pkgs, ... }:
let
  # Decode a JSON \u escape, since Nix strings have no \u support
  fromEscape = s: builtins.fromJSON ("\"" + s + "\"");
  hex4 = n: "\\u" + lib.toHexString n;

  # Nerd Font glyph from a hex codepoint (handles codepoints above U+FFFF)
  nf =
    h:
    let
      cp = lib.fromHexString h;
      v = cp - 65536;
    in
    if cp < 65536 then
      fromEscape (hex4 cp)
    else
      fromEscape (hex4 (55296 + v / 1024) + hex4 (56320 + lib.mod v 1024));

  esc = fromEscape "\\u001b";

  # Gradient colors, referenced as {$1}..{$10}
  gradient = [
    [
      81
      188
      254
    ]
    [
      105
      181
      254
    ]
    [
      130
      173
      253
    ]
    [
      154
      166
      253
    ]
    [
      169
      160
      253
    ]
    [
      179
      154
      253
    ]
    [
      186
      153
      253
    ]
    [
      192
      163
      253
    ]
    [
      198
      167
      253
    ]
    [
      205
      173
      252
    ]
  ];
  ansi =
    c:
    "${esc}[38;2;${toString (builtins.elemAt c 0)};${toString (builtins.elemAt c 1)};${toString (builtins.elemAt c 2)}m${esc}[1m";

  # Placeholder name for color index i
  c = i: "{$" + toString i + "}";

  # Section header: gradient bar followed by a label
  bar =
    seq: label:
    let
      n = builtins.length seq;
    in
    "${c (builtins.head seq)}{$11}"
    + lib.concatMapStrings (i: "${c i}{$12}") (lib.sublist 1 (n - 2) seq)
    + "${c (lib.last seq)}{$13} ${label}";

  barA = [
    1
    2
    3
    4
    5
    6
    7
    8
    9
    10
    9
    8
    7
  ];
  barB = [
    10
    9
    8
    7
    6
    5
    4
    3
    2
    1
    2
    3
    4
  ];

  # Module key: colored tree branch, icon, padded label
  pad = w: s: s + lib.concatStrings (builtins.genList (_: " ") (w - builtins.stringLength s));
  key =
    col: tree: icon: name:
    "${c col}${tree} ${if icon == null then " " else nf icon}  ${pad 10 name}";

  # Best-guess codepoints, adjust here if an icon looks wrong
  icons = {
    bolt = "F140B";
    host = "F01C4";
    board = "F153C";
    cpu = "F4BC";
    gpu = "F0FB2";
    display = "F0379";
    sound = "F028";
    battery = "F089F";
    memory = "F035B";
    swap = "F0BCD";
    nixos = "F313";
    home = "F015";
    distro = "F17C";
    kernel = "F17C";
    bios = "F06D7";
    packages = "F03D6";
    processes = "F046E";
    shell = "F489";
    terminal = "F120";
    termfont = "F06D6";
    de = "F108";
    login = "F09E8";
    wm = "F2D0";
    theme = "F0272";
    font = "F06D6";
    opengl = "F01C7";
    vulkan = "F0238";
    bluetooth = "F00B1";
    btradio = "F00AF";
    wifi = "F1EB";
    dns = "F19A2";
    localip = "F0A5F";
    publicip = "F0A60";
    clock = "F0954";
    age = "F0954";
    uptime = "F017";
  };

  memPercent = {
    type = 3;
    green = 30;
    yellow = 70;
  };

  diskModule = col: tree: icon: name: folder: {
    type = "disk";
    key = key col tree icons.${icon} name;
    folders = [ folder ];
    percent = memPercent;
  };
in
{
  programs.fastfetch = {
    enable = true;

    settings = {
      logo = {
        type = "auto";
        source = "${pkgs.myPkgs.assets}/imgs/nixos.webp";
        height = 21;
        width = 45;
        padding = {
          top = 2;
          left = 3;
        };
      };

      display = {
        separator = " ";
        constants = (map ansi gradient) ++ [
          "┌──────" # {$11}
          "───────" # {$12}
          "──────┐" # {$13}
        ];
        percent = {
          type = 9;
          color = {
            green = "#51bcfe";
            yellow = "#abff4a";
            red = "#ff8f45";
          };
        };
      };

      modules = [
        "break"
        {
          type = "version";
          color.keys = "";
          key = "${c 4}${pad 39 ""}${nf icons.bolt}${nf icons.bolt} Fastfetch ";
          format = "${c 6}{2}";
        }

        {
          type = "custom";
          format = bar barA "Hardware ";
        }
        {
          type = "host";
          key = key 1 "├" icons.host "PC";
        }
        {
          type = "board";
          key = key 2 "├" icons.board "Board";
        }
        {
          type = "cpu";
          key = key 3 "├" icons.cpu "CPU";
        }
        {
          type = "gpu";
          key = key 4 "├" icons.gpu "GPU";
        }
        {
          type = "display";
          key = key 5 "├" icons.display "Display";
        }
        {
          type = "sound";
          key = key 6 "├" icons.sound "Sound";
        }
        {
          type = "battery";
          key = key 6 "├" icons.battery "Battery";
          format = "{manufacturer} {model-name} ({capacity})";
        }
        {
          type = "memory";
          key = key 7 "├" icons.memory "Memory";
          percent = memPercent;
        }
        {
          type = "swap";
          key = key 8 "├" icons.swap "Swap";
          percent = memPercent;
        }
        (diskModule 9 "├" "nixos" "NixOS" "/")
        (diskModule 10 "└" "home" "Home" "/home")

        {
          type = "custom";
          format = bar barB "Software ";
        }
        {
          type = "os";
          key = key 10 "├" icons.distro "Distro";
          format = "{name} {build-id} ({codename}) {arch}";
        }
        {
          type = "kernel";
          key = key 10 "├" icons.kernel "Kernel";
        }
        {
          type = "bios";
          key = key 9 "├" icons.bios "BIOS";
        }
        {
          type = "packages";
          key = key 9 "├" icons.packages "Packages";
        }
        {
          type = "processes";
          key = key 9 "├" icons.processes "Processes";
        }
        {
          type = "shell";
          key = key 8 "├" icons.shell "Shell";
        }
        {
          type = "terminal";
          key = key 7 "├" icons.terminal "Terminal";
        }
        {
          type = "terminalfont";
          key = key 6 "├" icons.termfont "Term Font";
        }
        {
          type = "de";
          key = key 5 "├" icons.de "DE";
        }
        {
          type = "lm";
          key = key 4 "├" icons.login "Login";
        }
        {
          type = "wm";
          key = key 3 "├" icons.wm "Window";
        }
        {
          type = "wmtheme";
          key = key 2 "├" icons.theme "Theme";
        }
        {
          type = "font";
          key = key 2 "├" icons.font "Font";
        }
        {
          type = "opengl";
          key = key 1 "├" icons.opengl "OpenGL";
        }
        {
          type = "vulkan";
          key = key 1 "└" icons.vulkan "Vulkan";
        }

        {
          type = "custom";
          format = bar barA "Connectivity";
        }
        {
          type = "bluetooth";
          key = key 1 "├" icons.bluetooth "Bluetooth";
          format = "{1} - {4}";
        }
        {
          type = "bluetoothradio";
          key = key 1 "├" icons.btradio "BT Radio";
          format = "{5}";
        }
        {
          type = "wifi";
          key = key 2 "├" icons.wifi "WiFi";
          format = "{4} - {7} - {13} GHz - {10}";
          showErrors = "never";
        }
        {
          type = "dns";
          key = key 4 "├" icons.dns "DNS";
        }
        {
          type = "localip";
          key = key 6 "├" icons.localip "Local IP";
          format = "{1} - {3}";
          showMac = true;
        }
        {
          type = "publicip";
          key = key 8 "└" icons.publicip "Public IP";
          format = "{1} - {2}";
        }

        {
          type = "custom";
          format = bar barB "Time ";
        }
        {
          type = "datetime";
          key = key 10 "├" icons.clock "Date/Time";
        }
        {
          type = "disk";
          key = key 6 "├" icons.age "OS Age";
          folders = "/";
          format = "{create-time:10} ({days} days)";
        }
        {
          type = "uptime";
          key = key 3 "└" icons.uptime "Uptime";
        }

        {
          type = "custom";
          format =
            pad 34 "" + lib.concatMapStrings (i: "${c i}${nf "F1105"}  ") (lib.reverseList (lib.range 1 10));
        }
      ];
    };
  };
}
