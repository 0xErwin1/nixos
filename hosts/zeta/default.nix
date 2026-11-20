{ pkgs, outputs, ... }:
{
  nixpkgs.overlays = [ outputs.overlays.aquamarine ];

  imports = [
    ./hardware-configuration.nix
    ../globals/mesh
    ../globals/mesh/secret.nix
    ../globals
    ../globals/android.nix
    ../globals/bluetooth.nix
    ../globals/pipewire.nix
    ./x11.nix
    ./cpu.nix
  ];

  systemd.services."NetworkManager-wait-online".enable = false;
  # Laptops have no stable host key for sops; the operator's age key unlocks
  # their secrets instead.
  sops.age.keyFile = "/home/iperez/.config/sops/age/keys.txt";

  networking = {
    hostName = "zeta";
    networkmanager = {
      enable = true;
    };
  };

  services = {
    gvfs.enable = true;
    usbmuxd.enable = true;
    fprintd.enable = true;
    resolved.enable = true;
    fwupd.enable = true;
    openssh.enable = true;
    gnome.gnome-keyring.enable = true;
  };

  location.provider = "geoclue2";

  security = {
    rtkit.enable = true;
    pam = {
      services = {
        ly.fprintAuth = true;
        login = {
          fprintAuth = true;
          enableGnomeKeyring = true;
        };
        i3lock = {
          fprintAuth = true;
          enable = true;
        };
      };
    };
  };

  environment.systemPackages = with pkgs; [
    cloudflared
  ];

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  system.stateVersion = "25.11";
}
