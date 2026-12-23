{ pkgs, ... }:
{
  nixpkgs.hostPlatform = "x86_64-linux";

  # Pop!_OS owns users and groups. userborn (on by default) would renumber
  # input/kvm/render/sgx and point root's shell at a nonexistent nix bash.
  services.userborn.enable = false;

  # KeePassXC (installed by home-manager) asks polkit for Quick Unlock, but the
  # host's polkitd reads actions from system dirs only, never ~/.nix-profile.
  environment.etc."polkit-1/actions/org.keepassxc.KeePassXC.policy".source =
    "${pkgs.keepassxc}/share/polkit-1/actions/org.keepassxc.KeePassXC.policy";

  # The nix polkit_gnome agent spawns /run/wrappers/bin/polkit-agent-helper-1,
  # a NixOS-only path. Link the host's setuid helper there so the password
  # check runs through Pop!_OS's own PAM stack.
  # Not security.wrappers: its build-time check can't see /usr/lib from the
  # sandbox, and its tmpfs on /run/wrappers would hide this link.
  security.enableWrappers = false;
  systemd.tmpfiles.rules = [
    "d /run/wrappers/bin 0755 root root -"
    "L+ /run/wrappers/bin/polkit-agent-helper-1 - - - - /usr/lib/polkit-1/polkit-agent-helper-1"
  ];
}
