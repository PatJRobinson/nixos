{
  lib,
  pkgs,
  ...
}: let
  neovimRepo = pkgs.fetchFromGitHub {
    owner = "PatJRobinson";
    repo = "kickstart.nvim";
    # This revision includes the existing NVIM_COLOURSCHEME hook.
    rev = "refs/heads/master";
    sha256 = "sha256-09mmXMp7iT8uUEqJtoXmP8YFt+BhvhxDdtT9KJ25VC8=";
  };
in {
  home.sessionVariables = {
    EDITOR = lib.mkDefault "nvim";
    NVIM_DARK_MODE = lib.mkDefault "0";
  };

  home.file.".config/nvim".source = neovimRepo;

  programs.neovim = {
    enable = true;
    package = import ../neovim/package.nix {inherit pkgs;};
    withRuby = false;
    withPython3 = false;
    plugins = [pkgs.vimPlugins.focus-nvim];
  };
}
