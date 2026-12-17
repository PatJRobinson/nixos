{
  lib,
  pkgs,
  ...
}: {
  home.sessionVariables = {
    NVIM_DARK_MODE = lib.mkForce "0";
    NVIM_COLOURSCHEME = "dayfox";
  };

  # Lazy resets runtimepath and packpath but retains stdpath("data")/site.
  xdg.dataFile = {
    "nvim/site/colors".source = "${pkgs.vimPlugins.nightfox-nvim}/colors";
    "nvim/site/lua/nightfox".source = "${pkgs.vimPlugins.nightfox-nvim}/lua/nightfox";
  };
}
