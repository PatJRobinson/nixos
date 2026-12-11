{
  lib,
  pkgs,
  userName,
  hostParams,
  sshCfg ? {},
  gitCfg ? {},
  envVars ? {},
  theme ? "softlight",
  codexPackage,
  ...
}: let
  wm = hostParams.wm;

  softlight = theme == "softlight";

  neovimLocal = false;

  codexWork = pkgs.writeShellScriptBin "codex-work" ''
    export CODEX_HOME="$HOME/.codex-work"
    ${pkgs.coreutils}/bin/mkdir -p -m 700 "$CODEX_HOME"
    exec ${codexPackage}/bin/codex "$@"
  '';

  darkMode = false;
  ghosttyTheme =
    if darkMode && !softlight
    then "Gruvbox Dark Hard"
    else "Gruvbox Light Hard";

  neovimRepo = pkgs.fetchFromGitHub {
    owner = "PatJRobinson";
    repo = "kickstart.nvim";
    # This revision includes the existing NVIM_COLOURSCHEME hook.
    rev = "refs/heads/master";
    sha256 = "sha256-09mmXMp7iT8uUEqJtoXmP8YFt+BhvhxDdtT9KJ25VC8=";
  };

  zoteroRepo = pkgs.fetchFromGitHub {
    owner = "PatJRobinson";
    repo = "zotero-add";
    rev = "/refs/heads/main";
    sha256 = "sha256-R3rOwFlAyhlnQioVlraSUEkrR4geP5cFMEDHJONPPBg=";
  };

  wallpapers_dir =
    if wm.displayParams.displayType == "ultrawide"
    then
      if darkMode
      then ./wallpapers-ultrawide-dark
      else ./wallpapers-ultrawide-light
    else if darkMode
    then ./wallpapers-dark
    else ./wallpapers-light;
in {
  xdg.configFile."flameshot/flameshot.ini".text = ''
    [General]
    useGrimAdapter=true
  '';

  home = {
    username = userName;
    homeDirectory = "/home/${userName}";
    stateVersion = "25.05";

    # Example environment variables
    sessionVariables =
      {
        EDITOR = "nvim";
        PAGER = "less";
        NVIM_DARK_MODE =
          if darkMode
          then "1"
          else "0";
      }
      // envVars;

    # Packages to install
    packages = with pkgs;
      [
        gnumake
        wlsunset
        dunst
        hyprlock
        rofi
        mesa-demos
        zsh-powerlevel10k
        fastfetch
        htop
        wget
        curl
        rsync
        qutebrowser
        bitwarden-cli
        libnotify
        nix-direnv
        lua-language-server
        yaml-language-server
        nil
        marksman
        (flameshot.override {enableWlrSupport = true;})
        alejandra
        bluetuith
        gdu
        (import ./modules/rust-packages/keifu.nix {inherit pkgs;})
        heroic
        libreoffice-qt
        jq
        termusic

        # latex
        texpresso
        tectonic
        texlive.combined.scheme-full
        lazygit

        zip
        unzip

        tmux
      ]
      ++ [codexPackage codexWork]
      ++ pkgs.lib.optional neovimLocal neovim;

    # OpenSSH rejects a config symlink into the group-writable Determinate Nix
    # store. Materialise Home Manager's generated config as a private file
    # after links are created; `force` below lets later activations refresh it.
    activation.materializeSshConfig = lib.hm.dag.entryAfter ["linkGeneration"] ''
      ssh_config="$HOME/.ssh/config"
      if [[ -L "$ssh_config" ]]; then
        ssh_config_source="$(${pkgs.coreutils}/bin/readlink -f -- "$ssh_config")"
        ssh_config_temporary="$ssh_config.home-manager-copy"
        ${pkgs.coreutils}/bin/cp -- "$ssh_config_source" "$ssh_config_temporary"
        ${pkgs.coreutils}/bin/chmod 0600 "$ssh_config_temporary"
        ${pkgs.coreutils}/bin/mv -f -- "$ssh_config_temporary" "$ssh_config"
      fi
    '';

    file =
      {
        "wallpapers/".source = wallpapers_dir;
        ".local/bin/set-random-wallpaper.sh".source = ./hyprland-scripts/set-random-wallpaper.sh;

        ".p10k.zsh".source = ./p10k-config/.p10k.zsh;

        # lazygit custom keybinds
        ".config/lazygit/config.yml".text = ''
          customCommands:
            - key: "V"
              context: "global"
              description: "View historical file"
              command: 'git show "{{.SelectedCommit.Hash}}:{{.SelectedCommitFile.Name}}" | nvim -R -c "file {{.SelectedCommitFile.Name}}" -c "filetype detect" -'
              output: terminal
        '';

        # set gruvbox theme
        ".config/ghostty/config".text = ''
          ${''
            theme = ${ghosttyTheme}
             app-notifications = no-clipboard-copy
          ''}
        '';

        ".local/bin/zotero-add".source = zoteroRepo;
        ".local/firejail/qute-casual/.config/qutebrowser/config.py" = {
          text =
            builtins.readFile (
              if darkMode
              then ./qutebrowser/colours-dark.py
              else ./qutebrowser/colours-light.py
            )
            + builtins.readFile ./qutebrowser/config.py
            + ''
              c.colors.webpage.darkmode.enabled = ${
                if darkMode
                then "True"
                else "False"
              }
              config.load_autoconfig(False)
            '';
        };
      }
      // pkgs.lib.optionalAttrs (wm.type == "hypr") {
        ".config/rofi".source = ./rofi;
        # src: https://github.com/poetaste/dotfiles.git
        ".config/waybar/config".source = ./waybar/config;
        ".config/waybar/style.css".source =
          if darkMode
          then ./waybar/style-dark.css
          else ./waybar/style-light.css;
        ".config/waybar/scripts".source = ./waybar/scripts;
      }
      // pkgs.lib.optionalAttrs (sshCfg.enable or false) {
        ".ssh/config".force = true;
      }
      // pkgs.lib.optionalAttrs (!neovimLocal) {
        ".config/nvim".source = neovimRepo;
      };
  };

  xdg.dataFile."nvim/site/plugin/ghostty-palette.lua".text = ''
    local palette = {}
    for line in io.lines('${pkgs.ghostty}/share/ghostty/themes/${ghosttyTheme}') do
      local index, color = line:match('^palette%s*=%s*(%d+)=(#%x%x%x%x%x%x)%s*$')
      if index and tonumber(index) < 16 then
        palette['terminal_color_' .. index] = color
      end
    end

    vim.api.nvim_create_autocmd('TermOpen', {
      group = vim.api.nvim_create_augroup('GhosttyPalette', { clear = true }),
      callback = function(event)
        for name, color in pairs(palette) do
          vim.b[event.buf][name] = color
        end
      end,
    })
  '';

  systemd.user.services.pipewire = {
    Unit = {Description = "PipeWire Multimedia Service";};
    Service = {
      ExecStart = "${pkgs.pipewire}/bin/pipewire";
      Restart = "on-failure";
    };
    Install = {WantedBy = ["default.target"];};
  };

  systemd.user.services.wireplumber = {
    Unit = {
      Description = "WirePlumber Session Manager";
      After = ["pipewire.service"];
    };
    Service = {
      ExecStart = "${pkgs.wireplumber}/bin/wireplumber";
      Restart = "on-failure";
    };
    Install = {WantedBy = ["default.target"];};
  };

  systemd.user.services.pipewire-pulse = {
    Unit = {
      Description = "PipeWire PulseAudio";
      After = ["pipewire.service"];
    };
    Service = {
      ExecStart = "${pkgs.pipewire}/bin/pipewire-pulse";
      Restart = "on-failure";
    };
    Install = {WantedBy = ["default.target"];};
  };

  programs =
    {
      home-manager.enable = true;
      foot.enable = true;
      ghostty.enable = true;
      ripgrep.enable = true;
      lsd.enable = true;
      bat.enable = true;
      fzf.enable = true;
      git = gitCfg;
      yazi = {
        enable = true;
        shellWrapperName = "yy";
      };

      direnv.enable = true;
      zathura.enable = true;

      zsh = {
        enable = true;

        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;

        oh-my-zsh = {
          # "ohMyZsh" without Home Manager
          enable = true;
        };

        plugins = [
          {
            name = "powerlevel10k";
            src = pkgs.zsh-powerlevel10k;
            file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
          }
        ];

        initContent = ''
            [[ ! -f ${./p10k-config/.p10k.zsh} ]] || source ${./p10k-config/.p10k.zsh}

          source ${./shell/functions.sh}
        '';
      };

      neovim =
        if neovimLocal
        then {enable = false;}
        else {
          enable = true;
          package = import ./neovim/package.nix {inherit pkgs;};
          withRuby = false;
          withPython3 = false;
          plugins = with pkgs.vimPlugins; [
            focus-nvim
          ];
        };
      # tmux = {
      #   enable = true;
      #   shell = "${pkgs.zsh}/bin/zsh";
      #   terminal = "tmux-256color";
      #   historyLimit = 100000;
      #   plugins = with pkgs; [
      #     tmuxPlugins.better-mouse-mode
      #   ];
      #   extraConfig = ''
      #   '';
      # };
      ssh = sshCfg;
    }
    // pkgs.lib.optionalAttrs (wm.type == "hypr") {
      waybar = {
        enable = true;
        systemd.enable = false;
      };
    };

  imports =
    [
      ./modules/brave.nix
      ./modules/firefox.nix
      ./modules/obs.nix
    ]
    ++ pkgs.lib.optional softlight ./modules/softlight.nix
    ++ pkgs.lib.optionals (wm.type == "hypr") [
      (import ./modules/notifications.nix {inherit theme darkMode;})
      ./modules/bash.nix
      (import ./modules/calendar.nix {inherit theme darkMode;})
      ./modules/battery-warning.nix
      ./modules/hyprpaper.nix
      (import ./modules/hyprland.nix {displayParams = wm.displayParams;})
      (import ./modules/visualisation.nix)
    ];

  services =
    if (wm.type == "hypr")
    then {
      hyprsunset.enable = true;
    }
    else {};
}
