{
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;

    config = {
      global = {
        load_dotenv = true;
        hide_env_diff = true;
        strict_env = true;
        warn_timeout = "10s";
        log_format = "direnv: %s";
        log_filter = "^$";
      };
    };

    stdlib = ''
      # Store project layouts cleanly inside XDG_DATA_HOME with readable hashes
      declare -A direnv_layout_dirs
      direnv_layout_dir() {
        local hash path
        echo "''${direnv_layout_dirs[$PWD]:=$(
          hash="$(sha1sum - <<< "$PWD" | head -c 16)"
          path="''${PWD//[^a-zA-Z0-9]/-}"
          echo "''${XDG_DATA_HOME:-$HOME/.local/share}/direnv/layouts/''${hash}-''${path#-}"
        )}"
      }

      # Clean python venv layout helper (`layout uv` / `layout venv`)
      layout_uv() {
        if [[ -d ".venv" ]]; then
          VIRTUAL_ENV="$(pwd)/.venv"
        fi

        if [[ -z $VIRTUAL_ENV || ! -d $VIRTUAL_ENV ]]; then
          log_status "No uv project exists. Executing \`uv venv\` to create one."
          uv venv
          VIRTUAL_ENV="$(pwd)/.venv"
        fi

        PATH_add "$VIRTUAL_ENV/bin"
        export UV_ACTIVE=1
        export VIRTUAL_ENV
      }
    '';
  };

  home.persistence."/persist" = {
    directories = [
      {
        directory = ".local/share/direnv";
        mode = "0700";
      }
    ];
  };
}
