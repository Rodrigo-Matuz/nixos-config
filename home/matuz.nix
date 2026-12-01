{ lib, pkgs, ... }:

{
  imports = [
    ./modules.nix
  ];

  # Keep the Home Manager package set aligned with the workstation's unfree
  # policy. Individual modules should not repeat this setting.
  nixpkgs.config.allowUnfree = true;

  # Workstation Git identity; the portable installer collects its own.
  matuz.git.authorName = "Rodrig-Matuz";
  matuz.git.authorEmail = "rodrigosantoslima1311@gmail.com";

  # Monitors: DP-1 left, DP-2 right, and the vertical HDMI-A-1 to the right of
  # everything when it is plugged in. Rules for unplugged outputs are ignored,
  # and any other output falls back to automatic placement.
  matuz.hyprland = {
    monitors = [
      { name = "DP-1"; mode = "1920x1080@60Hz"; position = "0x0"; }
      { name = "DP-2"; mode = "1920x1080@120Hz"; position = "1925x0"; }
      { name = "HDMI-A-1"; mode = "1920x1080@60Hz"; position = "auto-right"; transform = 3; }
    ];
    includeWorkspaceRules = true;
  };

  # Home
  home.username = "matuz";
  home.homeDirectory = "/home/matuz";
  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    libsecret
    (pkgs.writeShellScriptBin "copilot-login" ''
      if [ "$#" -eq 0 ]; then
        printf 'Usage: copilot-login COMMAND [ARGS...]\n' >&2
        exit 2
      fi
      # Scope the token to the requested command, not every login shell.
      token=$(gh auth token) || {
        printf 'Authenticate with gh auth login first.\n' >&2
        exit 1
      }
      export GITHUB_TOKEN="$token"
      unset token
      exec "$@"
    '')
  ];

  # Storage HD directories
  home.activation.storageHdLinks = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    link_storage() {
      source="$1"
      target="$2"
      if [ -e "$target" ] && [ ! -L "$target" ]; then
        printf 'Skipping storage link: %s exists and is not a symlink\n' "$target" >&2
        return
      fi
      run ln -sfnT "$source" "$target"
    }
    link_storage "/mnt/storage_hd/OBS Videos" "$HOME/Videos"
    link_storage "/mnt/storage_hd/Music" "$HOME/Music"
    link_storage "/mnt/storage_hd/Pictures" "$HOME/Pictures"
    link_storage "/mnt/storage_hd/Wallpapers" "$HOME/Wallpapers"
    link_storage "/mnt/workspace_linux/Repos" "$HOME/Repos"
  '';

  # Home Manager
  programs.home-manager.enable = true;
}
