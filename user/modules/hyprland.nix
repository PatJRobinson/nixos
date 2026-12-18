{displayParams, ...}: let
  display = displayParams.displayType;
  layout = if display == "ultrawide" then "master" else "dwindle";
  monitor = output: scale: ''
    hl.monitor({ output = "${output}", mode = "preferred", position = "auto", scale = ${scale} })
  '';
  internal = monitor "eDP-1" "1.333334";
  monitors =
    if display == "ultrawide" then monitor "" "1"
    else if display == "dual" then internal + monitor "DP-2" "1"
    else if display == "dual-4k" then internal + monitor "DP-2" "1.333334"
    else if display == "laptop" then internal
    else "";
in {
  home.file.".config/hypr/scripts".source = ../hyprland-scripts;
  home.file.".config/hypr/hyprland.lua".text = ''
    ${monitors}
    local layout = "${layout}"
    ${builtins.readFile ./hypr/hyprland.lua}
  '';

  home.file.".config/hypr/hyprlock.conf".source = ./hypr/hyprlock.conf;
  home.file.".config/hypr/hyprsunset.conf".source = ./hypr/hyprsunset.conf;
}
