{ lib, pkgs, ... }:
let
  fzfDefaultOptions = [
    "--bind \"ctrl-j:down,ctrl-k:up,alt-j:preview-down,alt-k:preview-up\""
    "--height='40%'"
    "--border='none'"
  ];
  fzfDefaultCommand = "fd --type f --hidden --follow --exclude .git";
in
{
  imports = [ ./starship.nix ];
  home.packages = with pkgs; [
    fnm
    grc
  ];

  programs = {
    eza.enable = true;
    bat.enable = true;
    atuin = {
      enable = true;
      enableZshIntegration = true;
      flags = [ "--disable-up-arrow" ];
      settings = {
        auto_sync = false;
        update_check = false;
      };
    };
    fzf = {
      enable = true;
      enableZshIntegration = true;
      defaultOptions = fzfDefaultOptions;
      defaultCommand = fzfDefaultCommand;
      # Atuin owns Ctrl-R; keep fzf off that binding.
      historyWidget.command = "";
    };
    readline = {
      enable = true;
      extraConfig = ''
        set bell-style none
      '';
    };

    zsh = {
      enable = true;
      autosuggestion.enable = true;
      enableCompletion = true;
      syntaxHighlighting.enable = true;
      initContent = ''
        [[ -s "/etc/grc.zsh" ]] && source /etc/grc.zsh
        setopt HIST_IGNORE_SPACE
        export FZF_DEFAULTS_OPTS="${lib.concatStringsSep " " fzfDefaultOptions}"
        export DEVELOPMENT="$HOME/dev"
        export HOULAK_DIR="$HOME/dev/work/Houlak"
        export PERSONAL_DIR="$HOME/dev/personal"
        export IGNIS_DIR="$HOME/dev/personal/Ignis"
        export HOME_MANAGER_DIR="$HOME/.home-manager"
        export NOTES_DIR="$HOME/.tabularium"
        export PATH="$PATH:$HOME/.cargo/bin:$HOME/.local/share/cargo/bin:$HOME/.local/bin:$HOME/.opencode/bin:$HOME/.cache/.bun/bin:$HOME/.local/share/go/bin"

        export XDG_CONFIG_HOME="$HOME/.config"
        export XDG_DATA_HOME="$HOME/.local/share"
        export XDG_CACHE_HOME="$HOME/.cache"
        export XDG_STATE_HOME="$HOME/.local/state"
        export XDG_SCRATCH_HOME="$HOME/Pictures/scratch"

        export TMUX_TMPDIR="$XDG_RUNTIME_DIR"
        export CARGO_HOME="$XDG_DATA_HOME/cargo"
        export GOPATH="$XDG_DATA_HOME/go"
        export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
        export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
        export _JAVA_OPTIONS=-Djava.util.prefs.userRoot="$XDG_CONFIG_HOME"/java
        export GPG_TTY=$(tty)

        export PNPM_HOME="$HOME/.local/share/pnpm"
        case ":$PATH:" in
          *":$PNPM_HOME:"*) ;;
          *) export PATH="$PNPM_HOME:$PATH" ;;
        esac
        tml() {
          local current_dir="$PWD"

          export TML_EDITOR_PANE=$(tmux display-message -p '#{pane_id}')

          tmux split-window -v -p 15 -c "$current_dir"
          export TML_BOTTOM_PANE=$(tmux display-message -p '#{pane_id}')

          tmux select-pane -t "$TML_EDITOR_PANE"
          tmux split-window -h -p 30 -c "$current_dir"
          export TML_AI_PANE=$(tmux display-message -p '#{pane_id}')

          tmux send-keys -t "$TML_AI_PANE" "$1" C-m
          tmux send-keys -t "$TML_EDITOR_PANE" "$EDITOR ." C-m

          tmux select-pane -t "$TML_EDITOR_PANE"
        }
        tmla() {
          tmux kill-pane -a
        }
        tml-close() {
          tmux kill-pane -t "$TML_AI_PANE" 2>/dev/null
          tmux kill-pane -t "$TML_BOTTOM_PANE" 2>/dev/null
        }

        __dev_project_cd() {
          local base="$1"
          local target

          target="$(
            find "$base" \
              \( -name .git -o -name node_modules -o -name deps -o -name _build -o -name dist -o -name build -o -name target \) -prune \
              -o -mindepth 1 -maxdepth 4 -type d -print 2>/dev/null \
              | sort -u \
              | fzf --preview 'eza -T -a --icons -L1 {}'
          )" || return

          [[ -n "$target" ]] && cd "$target"
        }

        unalias fp 2>/dev/null
        unalias wp 2>/dev/null

        function fp {
          __dev_project_cd "$PERSONAL_DIR"
        }

        function wp {
          __dev_project_cd "$HOME/dev/work"
        }

        # Run a command inside the CPU-capped build.slice (see cpu-limit.nix).
        # Use for heavy builds that would otherwise saturate the CPU:
        #   cap cargo build
        #   cap nix build .#foo
        # The slice limits total CPU usage across all processes in it, so
        # multiple parallel `cap` invocations still share the same budget.
        function cap {
          if [ $# -eq 0 ]; then
            echo "usage: cap <command> [args...]" >&2
            return 64
          fi
          systemd-run --user --quiet --collect --scope \
            --slice=build.slice --same-dir -- "$@"
        }
      '';
      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "fzf"
          "gh"
          "colorize"
          "urltools"
          "taskwarrior"
          "direnv"
          "fnm"
          "pyenv"
          "node"
        ];
      };
      shellAliases = {
        hwork = "cd $HOULAK_DIR";
        pdir = "cd $PERSONAL_DIR";
        idir = "cd $IGNIS_DIR";
        dev = "cd $DEVELOPMENT";
        hmanager = "cd $HOME_MANAGER_DIR";
        notes = "cd $NOTES_DIR";

        fnote = "vi $(mktemp -p \"$NOTES_DIR/privatum/notae-celeres\" --suffix=.md -t notae_XXXXX)";
        vi = "nvim $1";
        "v." = "nvim .";
        zed = "zeditor";
        "z." = "zeditor .";
        ls = "eza --group-directories-first --icons=auto";
        la = "eza --group-directories-first --icons -a";
        ll = "eza --group-directories-first --icons -l";
        c = "bat --style=plain --color=always --paging=never";
        tree = "eza -T --icons=auto";
        up = "docker compose up";
        upt = "docker compose -f docker-compose.test.yml up --abort-on-container-exit";
        down = "docker compose down";
        downt = "docker compose -f docker-compose.test.yml down";

        pl = "cd $(find ~/dev/personal -mindepth 1 -maxdepth 1 -type d | fzf --preview 'eza -T -a --icons -L1 {}')";
        wl = "cd $(find ~/dev/work -mindepth 1 -maxdepth 1 -type d | fzf --preview 'eza -T -a --icons -L1 {}')";
        ssh_fzf = ''ssh "$(awk "/^Host / {print \$2}" ~/.ssh/config | fzf)"'';
        docker_connect = ''docker ps >/dev/null 2>&1 || echo "Docker is not running" && docker exec -it $(docker ps --format "{{.Names}}" | fzf) /bin/sh'';
        vz = "fd -H -L -t f -a -e pdf -e epub -e djvu -0 --search-path ~ 2>/dev/null | fzf --read0 --bind 'enter:become(nohup zathura {} > /dev/null 2>&1 &)' --info=inline";
        paru = "paru --skipreview --bottomup $1";
        ge = "gentle-shell";
        fs = "fileflux-nightly";

        gs = "git status -sb";
        gps = "git push";
        gpl = "git pull";
        gbc = "git checkout -b";
      };
    };
  };
}
