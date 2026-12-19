{
  theme,
  darkMode,
}: {
  config,
  lib,
  pkgs,
  ...
}: let
  palette =
    if theme == "softlight"
    then {
      bg = "#f2e8da";
      fg = "#3d2b5a";
      muted = "#837a72";
      surface = "#e4dcd4";
      selected = "#e7d2be";
      border = "#d3c7bb";
    }
    else if darkMode
    then {
      bg = "#1d2021";
      fg = "#ebdbb2";
      muted = "#928374";
      surface = "#3c3836";
      selected = "#504945";
      border = "#504945";
    }
    else {
      bg = "#fbf1c7";
      fg = "#3c3836";
      muted = "#7c6f64";
      surface = "#ebdbb2";
      selected = "#d5c4a1";
      border = "#d5c4a1";
    };
  toggle = pkgs.writeShellApplication {
    name = "calendar-toggle";
    runtimeInputs = [pkgs.eww pkgs.hyprland pkgs.jq pkgs.coreutils];
    text = ''
      export EWW_CALENDAR_CONFIG=${lib.escapeShellArg "${config.xdg.configHome}/eww-calendar"}
      ${builtins.readFile ./calendar/toggle.sh}
    '';
  };
in {
  # Separate Eww configuration/daemon so future widgets can use ~/.config/eww.
  home.packages = [pkgs.eww toggle];
  xdg.configFile."eww-calendar/eww.yuck".source = ./calendar/eww.yuck;
  xdg.configFile."eww-calendar/eww.scss".text =
    builtins.concatStringsSep "\n" (lib.mapAttrsToList (name: value: "$" + name + ": ${value};") palette)
    + "\n"
    + builtins.readFile ./calendar/eww.scss;

  home.file.".config/hypr/hyprland.lua".text = lib.mkAfter ''
    -- A main-letter key plus the existing thumb modifier works well on Glove80.
    hl.bind("ALT + A", hl.dsp.exec_cmd("${toggle}/bin/calendar-toggle"))
  '';
}
