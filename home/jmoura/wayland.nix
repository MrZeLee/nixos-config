{
  pkgs,
  config,
  ...
}:
let
  # Wrap packages with nixGL for OpenGL support on non-NixOS systems
  wrapGL = pkg: config.lib.nixGL.wrap pkg;
in
{
  # single-renderD-fallback: upstream f44fecf (in 0.12.0), see the patch
  # header. Drop with aquamarine >= 0.12.
  nixpkgs.overlays = [
    (final: prev: {
      aquamarine = prev.aquamarine.overrideAttrs (o: {
        patches = (o.patches or [ ]) ++ [
          ../../pkgs/aquamarine/single-renderD-fallback.patch
        ];
      });
    })
  ];

  home.packages = with pkgs; [
    # Hyprland compositor and core tools
    (wrapGL hyprland)
    # nix-built Xwayland: system /usr/bin/Xwayland breaks under nixGL's LD_LIBRARY_PATH
    xwayland
    # NOTE:using dotfiles installtion so it can use pam
    # hyprlock
    hypridle
    hyprpaper
    wl-kbptr
    wlrctl

    # Hyprland plugins (note: may need version matching with hyprland)
    hyprlandPlugins.hy3 # Uncomment if you need hy3 plugin
    hyprcapture
    (wrapGL ksnip)

    # Screenshot & screen recording
    swappy
    wf-recorder
    (wrapGL gpu-screen-recorder) # hyprcapture records fullscreen/region video with it
    gifski # mp4 -> high-quality gif (used by record-toggle.sh)

    # Clipboard
    cliphist

    # File manager (used in your config)
    nautilus

    # Utilities
    wlr-randr
    wdisplays
    brightnessctl
    playerctl
    pamixer
    #used in the hyprland+hyprpaper, to see added monitors
    socat

    # XDG portal for screen sharing
    xdg-desktop-portal-hyprland
    xdg-desktop-portal-gtk
  ];

  # Polkit agent (for GUI privilege escalation, e.g. KeePassXC Quick Unlock).
  # Needs the helper wrapper from hosts/system-manager/jmoura to authenticate.
  services.polkit-gnome.enable = true;

  # Set Hyprland-related environment variables
  home.sessionVariables = {
    HYPRLAND_HY3 = "${pkgs.hyprlandPlugins.hy3}";
    HYPRLAND_HYPRCAPTURE = "${pkgs.hyprcapture}";
    # Recording result/transcode popups ignore plugin:hyprcapture:helper; they only see this.
    HYPRCAPTURE_HELPER = "${pkgs.hyprcapture}/bin/hyprcapture-ui";
    # LD_LIBRARY_PATH = "$HOME/.nix-profile/lib:/usr/local/lib\${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}";
  };

  # Enable XDG portal for screen sharing
  xdg.portal = {
    enable = true;
    xdgOpenUsePortal = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];
    config = {
      common.default = [ "gtk" ];
      hyprland.default = [
        "hyprland"
        "gtk"
      ];
    };
  };

  # Systemd user services for XDG portals (needed on non-NixOS)
  # Use nix-installed xdg-desktop-portal with correct XDG_DATA_DIRS
  #
  # After home-manager switch, run these commands to enable the services:
  #   systemctl --user daemon-reload
  #   systemctl --user enable xdg-desktop-portal.service xdg-desktop-portal-hyprland.service
  #   systemctl --user restart xdg-desktop-portal-hyprland xdg-desktop-portal
  #
  # The user-level services override the system ones in /usr/lib/systemd/user/
  systemd.user.services.xdg-desktop-portal = {
    Unit = {
      Description = "Portal service (Nix)";
      PartOf = [ "graphical-session.target" ];
      After = [
        "graphical-session.target"
        "xdg-desktop-portal-hyprland.service"
      ];
    };
    Service = {
      Type = "dbus";
      BusName = "org.freedesktop.portal.Desktop";
      ExecStart = "${pkgs.xdg-desktop-portal}/libexec/xdg-desktop-portal";
      Environment = [
        "XDG_DATA_DIRS=${config.home.profileDirectory}/share:/usr/local/share:/usr/share"
      ];
      Restart = "on-failure";
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

  systemd.user.services.xdg-desktop-portal-hyprland = {
    Unit = {
      Description = "Portal service (Hyprland implementation)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      # ConditionEnvironment = "WAYLAND_DISPLAY";
    };
    Service = {
      Type = "dbus";
      BusName = "org.freedesktop.impl.portal.desktop.hyprland";
      ExecStart = "${pkgs.xdg-desktop-portal-hyprland}/libexec/xdg-desktop-portal-hyprland";
      Restart = "on-failure";
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };

}
