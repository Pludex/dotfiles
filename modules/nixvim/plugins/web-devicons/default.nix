{ lib, ... }:
let
  inherit (lib) foldl' mapAttrs;

  # Normalize key into a PascalCase highlight suffix to prevent DevIcon* name collisions
  toHlName =
    prefix: raw:
    let
      parts = builtins.filter (s: builtins.isString s && s != "") (builtins.split "[^A-Za-z0-9]+" raw);
      cap =
        s: if s == "" then "" else (lib.toUpper (builtins.substring 0 1 s)) + (builtins.substring 1 (-1) s);
    in
    prefix + (lib.concatMapStrings cap parts);

  mkEntry = prefix: key: spec: {
    inherit (spec) icon;
    inherit (spec) color;
    cterm_color = spec.cterm;
    name = toHlName prefix key;
  };

  # Expand a list of keys sharing the same icon and color into an attrset
  mkGroup =
    prefix: keys: spec:
    listToAttrsWith (k: mkEntry prefix k spec) keys;

  listToAttrsWith = fn: keys: foldl' (acc: k: acc // { ${k} = fn k; }) { } keys;

  # Language and extension definitions grouped by ecosystem for single-point edits
  extGroups = {
    dotnetCode = mkGroup "Ext" [ "cs" "csx" "csproj" "sln" "slnx" ] {
      icon = "󰌛";
      color = "#9B4F96";
      cterm = "140";
    };
    dotnetBuild = mkGroup "Ext" [ "props" "targets" ] {
      icon = "󰨊";
      color = "#8A4FFF";
      cterm = "99";
    };
    dotnetRazor = mkGroup "Ext" [ "razor" "cshtml" ] {
      icon = "󰌛";
      color = "#A659B5";
      cterm = "140";
    };
    dotnetXaml = mkGroup "Ext" [ "xaml" "axaml" ] {
      icon = "󰨊";
      color = "#7C3AED";
      cterm = "93";
    };
    fsharp = mkGroup "Ext" [ "fs" "fsi" "fsx" "fsproj" ] {
      icon = "";
      color = "#378BBA";
      cterm = "74";
    };
    vbnet = mkGroup "Ext" [ "vb" "vbproj" ] {
      icon = "󰌛";
      color = "#7A4EAB";
      cterm = "98";
    };
    resx = mkGroup "Ext" [ "resx" ] {
      icon = "";
      color = "#9B4F96";
      cterm = "140";
    };
    cLang = mkGroup "Ext" [ "c" ] {
      icon = "";
      color = "#555555";
      cterm = "240";
    };
    cHeader = mkGroup "Ext" [ "h" ] {
      icon = "";
      color = "#A074C4";
      cterm = "139";
    };
    cppCode = mkGroup "Ext" [ "cpp" "cc" "cxx" "ipp" "tpp" ] {
      icon = "";
      color = "#F34B7D";
      cterm = "204";
    };
    cppHeader = mkGroup "Ext" [ "hpp" "hh" "hxx" ] {
      icon = "";
      color = "#C084FC";
      cterm = "141";
    };
    nix = mkGroup "Ext" [ "nix" ] {
      icon = "";
      color = "#7EBAE4";
      cterm = "74";
    };
    python = mkGroup "Ext" [ "py" "pyi" "pyx" "pxd" ] {
      icon = "";
      color = "#3572A5";
      cterm = "68";
    };
    rust = mkGroup "Ext" [ "rs" ] {
      icon = "";
      color = "#DEA584";
      cterm = "216";
    };
    lua = mkGroup "Ext" [ "lua" ] {
      icon = "";
      color = "#51A0CF";
      cterm = "75";
    };
    go = mkGroup "Ext" [ "go" ] {
      icon = "";
      color = "#00ADD8";
      cterm = "38";
    };
    ts = mkGroup "Ext" [ "ts" "mts" "cts" ] {
      icon = "";
      color = "#3178C6";
      cterm = "75";
    };
    react = mkGroup "Ext" [ "tsx" "jsx" ] {
      icon = "";
      color = "#61DAFB";
      cterm = "74";
    };
    js = mkGroup "Ext" [ "js" "mjs" "cjs" ] {
      icon = "";
      color = "#F7DF1E";
      cterm = "220";
    };
    json = mkGroup "Ext" [ "json" "jsonc" "json5" "jsonl" ] {
      icon = "";
      color = "#CBCB41";
      cterm = "185";
    };
    toml = mkGroup "Ext" [ "toml" ] {
      icon = "";
      color = "#9C4221";
      cterm = "130";
    };
    yaml = mkGroup "Ext" [ "yaml" "yml" ] {
      icon = "";
      color = "#CB171E";
      cterm = "160";
    };
    xml = mkGroup "Ext" [ "xml" ] {
      icon = "󰗀";
      color = "#E37933";
      cterm = "166";
    };
    shell = mkGroup "Ext" [ "sh" "bash" "zsh" ] {
      icon = "";
      color = "#89E051";
      cterm = "113";
    };
    fish = mkGroup "Ext" [ "fish" ] {
      icon = "";
      color = "#4EAA25";
      cterm = "71";
    };
    powershell = mkGroup "Ext" [ "ps1" "psm1" "psd1" ] {
      icon = "󰨊";
      color = "#5391FE";
      cterm = "75";
    };
    sql = mkGroup "Ext" [ "sql" ] {
      icon = "";
      color = "#E38C00";
      cterm = "172";
    };
    proto = mkGroup "Ext" [ "proto" ] {
      icon = "";
      color = "#4285F4";
      cterm = "69";
    };
    md = mkGroup "Ext" [ "md" ] {
      icon = "";
      color = "#519ABA";
      cterm = "74";
    };
    mdx = mkGroup "Ext" [ "mdx" ] {
      icon = "";
      color = "#FDB813";
      cterm = "220";
    };
    txt = mkGroup "Ext" [ "txt" ] {
      icon = "󰈙";
      color = "#89E051";
      cterm = "113";
    };
    rst = mkGroup "Ext" [ "rst" ] {
      icon = "󰈙";
      color = "#519ABA";
      cterm = "74";
    };
    lock = mkGroup "Ext" [ "lock" ] {
      icon = "";
      color = "#6E7681";
      cterm = "243";
    };
    log = mkGroup "Ext" [ "log" ] {
      icon = "";
      color = "#6E7681";
      cterm = "243";
    };
    config = mkGroup "Ext" [ "ini" "cfg" "conf" ] {
      icon = "";
      color = "#6D8086";
      cterm = "66";
    };
    tableData = mkGroup "Ext" [ "csv" "tsv" ] {
      icon = "";
      color = "#217346";
      cterm = "29";
    };
    archive = mkGroup "Ext" [ "zip" "tar" "gz" "xz" "zst" "7z" ] {
      icon = "";
      color = "#ECA517";
      cterm = "214";
    };
  };

  allExt = foldl' (acc: set: acc // set) { } (builtins.attrValues extGroups);

  filenameGroups = {
    aiInstructions =
      (mkGroup "File" [ "AGENTS.md" ] {
        icon = "󰚩";
        color = "#42A5F5";
        cterm = "75";
      })
      // (mkGroup "File" [ "CLAUDE.md" ] {
        icon = "󰚩";
        color = "#D97757";
        cterm = "173";
      })
      // (mkGroup "File" [ "GEMINI.md" ] {
        icon = "󰚩";
        color = "#8E75B2";
        cterm = "104";
      })
      // (mkGroup "File" [ "CURSORRULES" ".cursorrules" ] {
        icon = "󰚩";
        color = "#7E8A97";
        cterm = "102";
      })
      // (mkGroup "File" [ "copilot-instructions.md" ] {
        icon = "󰚩";
        color = "#58A6FF";
        cterm = "75";
      });

    docs =
      (mkGroup "File" [ "README" "README.md" "CONTRIBUTING.md" ] {
        icon = "";
        color = "#519ABA";
        cterm = "74";
      })
      // (mkGroup "File" [ "CHANGELOG.md" ] {
        icon = "";
        color = "#4CC38A";
        cterm = "78";
      })
      // (mkGroup "File" [ "CODE_OF_CONDUCT.md" ] {
        icon = "";
        color = "#E05252";
        cterm = "167";
      })
      // (mkGroup "File" [ "SECURITY.md" "TODO.md" ] {
        icon = "󰒃";
        color = "#E5A93C";
        cterm = "214";
      })
      // (mkGroup "File" [ "LICENSE" "LICENSE.md" "LICENSE.txt" ] {
        icon = "󰿃";
        color = "#D4AF37";
        cterm = "178";
      });

    gitAndEditor =
      (mkGroup "File" [ ".gitignore" ".gitattributes" ".gitmodules" ".gitkeep" ".mailmap" ] {
        icon = "";
        color = "#F05032";
        cterm = "202";
      })
      // (mkGroup "File" [ ".editorconfig" ] {
        icon = "";
        color = "#8A9BA8";
        cterm = "109";
      });

    formatAndLint =
      (mkGroup "File"
        [
          ".prettierrc"
          ".prettierrc.json"
          ".prettierrc.json5"
          ".prettierrc.yml"
          ".prettierrc.yaml"
          ".prettierrc.js"
          ".prettierrc.mjs"
          ".prettierrc.cjs"
          ".prettierrc.toml"
          "prettier.config.js"
          "prettier.config.mjs"
          "prettier.config.cjs"
          "prettier.config.ts"
        ]
        {
          icon = "";
          color = "#56B3B4";
          cterm = "73";
        }
      )
      // (mkGroup "File" [ ".prettierignore" ] {
        icon = "";
        color = "#6E7681";
        cterm = "243";
      })
      // (mkGroup "File"
        [
          "eslint.config.js"
          "eslint.config.mjs"
          "eslint.config.cjs"
          "eslint.config.ts"
          ".eslintrc"
          ".eslintrc.json"
          ".eslintrc.js"
        ]
        {
          icon = "";
          color = "#4B32C3";
          cterm = "56";
        }
      )
      // (mkGroup "File" [ ".eslintignore" ] {
        icon = "";
        color = "#6E7681";
        cterm = "243";
      })
      // (mkGroup "File" [ "biome.json" "biome.jsonc" ] {
        icon = "";
        color = "#60A5FA";
        cterm = "75";
      });

    env =
      (mkGroup "File" [ ".env" ".env.local" ".env.development" ] {
        icon = "";
        color = "#ECD53F";
        cterm = "221";
      })
      // (mkGroup "File" [ ".env.production" ] {
        icon = "";
        color = "#E05252";
        cterm = "167";
      })
      // (mkGroup "File" [ ".env.staging" ] {
        icon = "";
        color = "#ECA517";
        cterm = "214";
      })
      // (mkGroup "File" [ ".env.test" ] {
        icon = "";
        color = "#56B6C2";
        cterm = "73";
      })
      // (mkGroup "File" [ ".env.example" ".env.sample" ".env.template" ] {
        icon = "";
        color = "#7E8A97";
        cterm = "102";
      });

    nix =
      (mkGroup "File"
        [
          ".envrc"
          "flake.nix"
          "default.nix"
          "shell.nix"
          "configuration.nix"
          "hardware-configuration.nix"
          "home.nix"
          "overlays.nix"
        ]
        {
          icon = "";
          color = "#7EBAE4";
          cterm = "74";
        }
      )
      // (mkGroup "File" [ "flake.lock" ] {
        icon = "";
        color = "#5C6773";
        cterm = "241";
      });

    dotnet =
      (mkGroup "File" [ "global.json" "Directory.Packages.props" "Packages.props" "appsettings.json" ] {
        icon = "󰌛";
        color = "#9B4F96";
        cterm = "140";
      })
      // (mkGroup "File" [ "nuget.config" ] {
        icon = "󰌛";
        color = "#004880";
        cterm = "24";
      })
      // (mkGroup "File" [ "Directory.Build.props" "Directory.Build.targets" ] {
        icon = "󰨊";
        color = "#8A4FFF";
        cterm = "99";
      })
      // (mkGroup "File" [ "appsettings.Development.json" ] {
        icon = "";
        color = "#7EBAE4";
        cterm = "74";
      })
      // (mkGroup "File" [ "appsettings.Production.json" ] {
        icon = "";
        color = "#E05252";
        cterm = "167";
      })
      // (mkGroup "File" [ "appsettings.Staging.json" ] {
        icon = "";
        color = "#ECA517";
        cterm = "214";
      })
      // (mkGroup "File" [ "launchSettings.json" ] {
        icon = "";
        color = "#8A9BA8";
        cterm = "109";
      });

    buildSystems =
      (mkGroup "File" [ "CMakeLists.txt" "CMakePresets.json" "CMakeUserPresets.json" ] {
        icon = "";
        color = "#064F8C";
        cterm = "25";
      })
      // (mkGroup "File" [ "Makefile" "Justfile" "Taskfile.yml" "Taskfile.yaml" ] {
        icon = "";
        color = "#D97706";
        cterm = "172";
      })
      // (mkGroup "File" [ "meson.build" "meson_options.txt" ] {
        icon = "";
        color = "#009999";
        cterm = "37";
      });

    python =
      (mkGroup "File" [ "pyproject.toml" "setup.py" "setup.cfg" "Pipfile" ".python-version" ] {
        icon = "";
        color = "#3572A5";
        cterm = "68";
      })
      // (mkGroup "File" [ "requirements.txt" ] {
        icon = "";
        color = "#4B8BBE";
        cterm = "68";
      })
      // (mkGroup "File" [ "Pipfile.lock" "poetry.lock" "uv.lock" ] {
        icon = "";
        color = "#5C6773";
        cterm = "241";
      });

    rust =
      (mkGroup "File" [ "Cargo.toml" "rustfmt.toml" ".rustfmt.toml" "clippy.toml" ] {
        icon = "";
        color = "#DEA584";
        cterm = "216";
      })
      // (mkGroup "File" [ "Cargo.lock" ] {
        icon = "";
        color = "#5C6773";
        cterm = "241";
      });

    lua = mkGroup "File" [ "init.lua" "stylua.toml" ".stylua.toml" ] {
      icon = "";
      color = "#51A0CF";
      cterm = "75";
    };

    docker =
      (mkGroup "File"
        [
          "Dockerfile"
          "Dockerfile.dev"
          "Dockerfile.prod"
          "docker-compose.yml"
          "docker-compose.yaml"
          "compose.yml"
          "compose.yaml"
        ]
        {
          icon = "󰡨";
          color = "#2496ED";
          cterm = "33";
        }
      )
      // (mkGroup "File" [ ".dockerignore" ] {
        icon = "󰡨";
        color = "#6E7681";
        cterm = "243";
      });

    shellsAndTmux =
      (mkGroup "File" [ ".bashrc" ".bash_profile" ".zshrc" ".zprofile" ".profile" ] {
        icon = "";
        color = "#89E051";
        cterm = "113";
      })
      // (mkGroup "File" [ ".tmux.conf" ] {
        icon = "";
        color = "#1BB91F";
        cterm = "34";
      });

    nodeAndFrontend =
      (mkGroup "File" [ "package.json" ] {
        icon = "";
        color = "#5FA04E";
        cterm = "71";
      })
      // (mkGroup "File"
        [
          "package-lock.json"
          "pnpm-lock.yaml"
          "yarn.lock"
          "bun.lock"
          "bun.lockb"
        ]
        {
          icon = "";
          color = "#5C6773";
          cterm = "241";
        }
      )
      // (mkGroup "File" [ "pnpm-workspace.yaml" ] {
        icon = "";
        color = "#F9AD00";
        cterm = "214";
      })
      // (mkGroup "File" [ "tsconfig.json" "tsconfig.app.json" "tsconfig.node.json" ] {
        icon = "";
        color = "#3178C6";
        cterm = "75";
      })
      // (mkGroup "File" [ "vite.config.ts" "vite.config.js" ] {
        icon = "";
        color = "#BD34FE";
        cterm = "135";
      })
      // (mkGroup "File" [ "vitest.config.ts" ] {
        icon = "";
        color = "#729B1B";
        cterm = "106";
      })
      // (mkGroup "File" [ "tailwind.config.js" "tailwind.config.ts" ] {
        icon = "󱏿";
        color = "#06B6D4";
        cterm = "38";
      });
  };

  allFilenames = foldl' (acc: set: acc // set) { } (builtins.attrValues filenameGroups);
in
{
  plugins.web-devicons = {
    enable = true;
    settings = {
      default = true;
      color_icons = true;
      strict = true;

      override = allExt;
      override_by_filename = allFilenames;
      override_by_extension = mapAttrs (_: v: v // { name = "ByExt" + v.name; }) allExt;
    };
  };
}
