{ config, ... }:
{
  imports = [
    ../../theme
    ./dependencies.nix
    ../../wayland/wofi
    ./hyprlock.nix
    ./hyprpaper.nix
  ];

  services.gammastep = {
    enable = true;
    provider = "geoclue2";
    tray = false;
    temperature = {
      day = 5000;
      night = 4000;
    };
    settings = {
      general = {
        adjustment-method = "wayland";
      };
    };
  };

  # xdg-desktop-portal-hyprland config. On the hybrid Intel + NVIDIA setup the
  # default DMA-BUF screencast path produces an empty PipeWire stream: the
  # picker shows, the user selects a source, but no frames are ever delivered
  # to consumers (Slack, Firefox, Meet, ...). Forcing SHM transport bypasses
  # the broken DMA-BUF import on the NVIDIA secondary GPU at the cost of some
  # CPU copies, which is acceptable for screen sharing.
  xdg.configFile."hypr/xdph.conf".text = ''
    screencopy {
        force_shm = true
    }
  '';

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    xwayland.enable = true;

    plugins = [ ];

    # The generated hyprland.lua requires these in name order.
    extraLuaFiles = {
      "10-settings" = ./lua/10-settings.lua;
      "20-binds" = ./lua/20-binds.lua;
      "30-rules" = ./lua/30-rules.lua;

      # Border colors come from the active wl-theme (home-manager/global/theme).
      # Loaded last so a missing theme link only loses the colors: a Lua error
      # aborts every require that follows it.
      "90-theme" = ''
        dofile("${config.xdg.stateHome}/wl-theme/current/hyprland.lua")
      '';
    };
  };
}
