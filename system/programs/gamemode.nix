{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  inherit (inputs) nix-gaming;

  inherit (pkgs.writers) writeDash;

  hyprctl = "${lib.getExe' pkgs.hyprland "hyprctl"} -i 0";
  # powerprofilesctl = lib.getExe pkgs.power-profiles-daemon;
  notify-send = lib.getExe pkgs.libnotify;
  makoctl = lib.getExe' pkgs.mako "makoctl";
  jq_command = lib.getExe pkgs.jq;
  xargs = lib.getExe' pkgs.findutils "xargs";
  pgrep = lib.getExe' pkgs.procps "pgrep";
  pkill = lib.getExe' pkgs.procps "pkill";

  startScript = writeDash "gamemode-start" ''
    ${notify-send} -u low -a 'Gamemode' 'Optimizations activated'
    ${hyprctl} eval 'hl.config({
      animations = { enabled = false },
      decoration = { shadow = { enabled = false }, blur = { enabled = false }, rounding = 0 },
      general = { gaps_in = 0, gaps_out = 0, border_size = 1 },
      input = { kb_layout = "us_intl_dead_grave_and_dead_tilde_LSGT", kb_options = "caps:none" },
    })'
    ${hyprctl} devices -j | ${jq_command} -r '.mice.[] | select(.name|test("^.*touchpad.*$")) | .name' | ${xargs} -I _ ${hyprctl} eval "hl.device({ name = '_', enabled = false })"
    if ${pgrep} -fx "swww-daemon"; then
      ${pkill} -fx "swww-daemon"
    fi
    if ${pgrep} -fx "^waybar.*"; then
      ${pkill} -fx "^waybar.*"
    fi
    ${makoctl} mode -a 'do-not-disturb'
  '';
  endScript = writeDash "gamemode-end" ''
    ${hyprctl} reload
    ${hyprctl} devices -j | ${jq_command} -r '.mice.[] | select(.name|test("^.*touchpad.*$")) | .name' | ${xargs} -I _ ${hyprctl} eval "hl.device({ name = '_', enabled = true })"
    ${makoctl} mode -r 'do-not-disturb'
    ${notify-send} -u low -a 'Gamemode' 'Optimizations deactivated'
  '';
in
{
  imports = [
    nix-gaming.nixosModules.platformOptimizations
  ];

  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        softrealtime = "auto";
        renice = 15;
      };
      custom = {
        start = startScript.outPath;
        end = endScript.outPath;
      };
    };
  };
}
