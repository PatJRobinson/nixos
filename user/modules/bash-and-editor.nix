{bash}: {...}: {
  imports = [
    bash
    ./neovim.nix
    ./neovim-dayfox.nix
  ];

  # Keep Kickstart's init.lua in the config directory.
  programs.neovim.sideloadInitLua = true;
}
