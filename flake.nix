{
  description = "Nixos system configuration builder";

  inputs = {
    nixpkgs-26-11.url = "github:nixos/nixpkgs/nixos-26.11";
    home-manager-26-11.url = "github:nix-community/home-manager/release-26.11";
    home-manager-26-11.inputs.nixpkgs.follows = "nixpkgs-26-11";

    nixpkgs-26-05.url = "github:nixos/nixpkgs/nixos-26.05";
    home-manager-26-05.url = "github:nix-community/home-manager/release-26.05";
    home-manager-26-05.inputs.nixpkgs.follows = "nixpkgs-26-05";

    nixpkgs-unstable.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    home-manager-unstable.url = "github:nix-community/home-manager";
    home-manager-unstable.inputs.nixpkgs.follows = "nixpkgs-unstable";
    # Keep Flyline and its own locked nixpkgs independent of routine channel updates.
    flyline.url = "github:HalFrgrd/flyline/219fc72abc805882bfaef6d6899d182486aacdf3";
    nix-flatpak.url = "github:gmodena/nix-flatpak/";

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
  };

  outputs = {
    self,
    nixpkgs-26-11,
    home-manager-26-11,
    nixpkgs-26-05,
    home-manager-26-05,
    nixpkgs-unstable,
    home-manager-unstable,
    flyline,
    nix-flatpak,
    determinate,
  }: let
    system = "x86_64-linux";
  in {
    packages.${system}.neovim-terminal-yank = import ./user/neovim/package.nix {
      pkgs = nixpkgs-26-11.legacyPackages.${system};
    };

    homeModules = rec {
      bash = {
        lib,
        pkgs,
        ...
      }: {
        imports = [./user/modules/bash.nix];
        _module.args.flylinePackage = lib.mkDefault flyline.packages.${pkgs.stdenv.hostPlatform.system}.flyline;
        _module.args.enableFlyline = lib.mkDefault true;
        programs.fzf.enable = true;
      };

      neovim = ./user/modules/neovim.nix;
      bash-and-editor = import ./user/modules/bash-and-editor.nix {inherit bash;};
    };

    lib = {
      mkHostCfg = {
        hostName,
        hardwareConfigurationFile,
        channel,
        flakePath,
        defaultUserName,
        gpuSupport ? null, # "nvidia | "amd" | "intel" | null
        theme ? "softlight",
        hostParams,
        firewallCfg ? {},
        extraModules ? [],
        extraPackageNames ? [],
        enableDocker ? true,
        enableObs ? true,
        flatpakConfig ? {enable = false;},
      }: {
        inherit hostName hardwareConfigurationFile channel flakePath defaultUserName gpuSupport theme hostParams firewallCfg extraModules extraPackageNames enableDocker enableObs flatpakConfig;
        hm =
          if channel == "26.11"
          then home-manager-26-11
          else if channel == "26.05"
          then home-manager-26-05
          else if channel == "unstable"
          then home-manager-unstable
          else null;
        nixpkgs =
          if channel == "26.11"
          then nixpkgs-26-11
          else if channel == "26.05"
          then nixpkgs-26-05
          else if channel == "unstable"
          then nixpkgs-unstable
          else null;
      };

      mkHost = {hostCfg}:
        with hostCfg;
          nixpkgs.lib.nixosSystem {
            inherit system;
            modules =
              [
                nix-flatpak.nixosModules.nix-flatpak
                determinate.nixosModules.default

                ({...}: {
                  _module.args.hostName = hostName;
                  _module.args.userName = defaultUserName;
                  _module.args.flakePath = flakePath;
                  _module.args.homeManagerPkg = hm.packages.${system}.home-manager;
                  _module.args.firewallCfg = firewallCfg;
                  _module.args.enableDocker = enableDocker;
                  _module.args.enableObs = enableObs;
                  _module.args.extraPackageNames = extraPackageNames;
                  _module.args.flatpakConfig = flatpakConfig;
                })
                ./host/base-configuration.nix
                hardwareConfigurationFile
              ]
              ++ nixpkgs.lib.optionals (gpuSupport == "nvidia") [./modules/nvidia-graphics.nix]
              #++ pkgs.lib.optionals (gpuSupport == "amd") [ ./modules/amd.nix ]
              ++ nixpkgs.lib.optionals (gpuSupport == "intel") [./modules/intel-graphics.nix]
              ++ extraModules;
          };

      mkHome = {
        hostCfg,
        userName,
        gitCfg ? {enable = false;},
        sshCfg ? {enable = false;},
        envVars ? {},
        enableFlyline ? true,
        extraHomeModules ? [],
      }:
        with hostCfg; let
          pkgs = nixpkgs.legacyPackages.${system};
        in
          hm.lib.homeManagerConfiguration {
            inherit pkgs;

            modules =
              [
                ./user/home.nix
              ]
              ++ extraHomeModules;

            extraSpecialArgs = {
              inherit pkgs hostParams userName sshCfg gitCfg envVars theme enableFlyline;
              flylinePackage = flyline.packages.${system}.flyline;
              codexPackage = nixpkgs-unstable.legacyPackages.${system}.codex;
            };
          };
    };
  };
}
