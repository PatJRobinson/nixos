{pkgs}: let
  neovim = pkgs.neovim-unwrapped;
in
  if neovim.version == "0.12.4"
  then
    neovim.overrideAttrs (old: {
      patches = (old.patches or []) ++ [./terminal-yank.patch];
    })
  else neovim
