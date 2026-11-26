{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Hyprland matches the canonical /proc/<pid>/exe of a client against each
  # rule with RE2::FullMatch, so a wrapped program needs its real binary.
  # Exact store paths keep a same-named binary from another path out.
  allowScreencopy = path: ''
    hl.permission({ binary = [[${lib.escapeRegex path}]], type = "screencopy", mode = "allow" })
  '';
in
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
      # Permission rules are only read when Hyprland starts.
      "05-permissions" = lib.concatStrings [
        (allowScreencopy "${pkgs.grim}/bin/grim")
        (allowScreencopy "${pkgs.hyprlock}/bin/hyprlock")
        (allowScreencopy "${config.wayland.windowManager.hyprland.finalPortalPackage}/libexec/.xdg-desktop-portal-hyprland-wrapped")
      ];
      # Registers the custom layout that 10-settings selects.
      "08-layout" = ./lua/08-layout.lua;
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
