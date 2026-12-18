# NixOS Config Generator

Reusable NixOS + Home Manager config builder.

This repo provides functions to build systems (`mkHost`) and user configs (`mkHome`), while keeping machine-specific config in a separate local flake.

---

## Idea

- This repo = shared logic + modules  
- Your local flake = host-specific + sensitive config  

Benefits:
- no secrets in git  
- reusable config across machines  
- reproducible builds (shared `flake.lock` commited to this repo)

---

## Usage

Set up a local directory, e.g.:

```
mkdir -p ~/nixos/config
```

Clone this repo:

```
git clone https://github.com/PatJRobinson/nixos.git ~/nixos/config-generator
```

Copy the example flake:

```
cp ~/nixos/config-generator/local-flake-example.nix ~/nixos/config/flake.nix
```

Modify the example with your user name, host name, and configuration options
Make sure the flake input `config-generator` points to the correct local Git
repository. Prefer `git+file:///absolute/path` for versioned local inputs so
the lock follows commits rather than mutable directory metadata.

Then, build and apply the config:

```
cd ~/nixos/config
nix flake update
sudo nixos-rebuild switch --flake .#<hostname>
home-manager switch --flake .#<user>@<hostname>
```

⚠️ Warning: Ensure userName matches a user defined in your current NixOS configuration (users.users). 
If not, you risk locking yourself out.

---

## Inputs

### mkHostCfg

Defines system parameters:

```
{
  hostName = "host";
  channel = "26.11" | "26.05" | "unstable";
  flakePath = self.outPath;
  gpuSupport = "nvidia" | "amd" | "intel" | null;
  theme = "softlight"; # optional; defaults to "softlight", or use "gruvbox"

  hostParams = {
    wm.type = "hypr";
    wm.displayParams.displayType = "dual";
  };
}
```

---

### mkHome

Defines user config:

```
{
  userName = "user";

  gitCfg = { ... };   # programs.git
  sshCfg = { ... };   # programs.ssh
  envVars = { ... };  # sessionVariables
  enableFlyline = true; # optional; advertise/use Flyline in local terminals
  extraHomeModules = [ ... ]; # optional machine-selected Home Manager modules
}
```

`extraHomeModules` lets a local flake conditionally add private or
machine-specific modules without making the public generator depend on them.
Put both the imported module and its host-specific option values in this list.

`enableFlyline` defaults to `true`. Configured SSH clients forward the originating
shell's `FLYLINE_ENABLE` preference; SSH sessions without it use normal Bash
editing. Both the client Home Manager and server NixOS configurations must be
applied. See [the shell documentation](user/shell/README.md) for temporary overrides.

### Codex work account

Home Manager installs `codex` and `codex-work` using the same Codex package.
`codex-work` sets `CODEX_HOME` to `~/.codex-work`, keeping work credentials,
settings, and history separate from the default `~/.codex` directory.
After applying the Home Manager config, run `codex-work login` and sign in
with your work account, then use `codex-work` as you would `codex`.

---

## Structure

```
flake.nix                       # builder functions
hosts/base-configuration.nix    # base configuration file
user/                           # home-manager config
modules/                        # shared modules
```

---
