{ pkgs, ... }:

{
  imports = [
    ./aliases.nix
    ./plugins.nix
  ];

  # Packages
  home.packages = with pkgs; [
    # JavaScript / TypeScript runtime
    bun
  ];

  programs = {
    # -------------------------------------------------------------------------
    # Fuzzy Finder
    # -------------------------------------------------------------------------
    fzf = {
      enable = true;
      enableZshIntegration = true;
      historyWidget.command = "";

      # Matuz Palette (matches the Vicinae theme at
      # ../vicinae/theme/matuz-palette.toml / matuz.dev). fzf is the menu
      # jerry.sh uses for all of its interactive prompts (anime picker,
      # episode picker, sub/dub choice, etc) -- it never passes its own
      # --color, so this is the only thing controlling jerry's colors.
      # Without it, fzf falls back to its default scheme where selected vs.
      # unselected rows are barely distinguishable.
      colors = {
        fg = "#fffff0"; # text.default
        "fg+" = "#ffffff"; # selected row text -- bright white, unmistakable
        bg = "#050505"; # core.background
        "bg+" = "#00226b"; # selected row background (list.item.selection)
        hl = "#1e65ff"; # matched characters -- core.accent / blue
        "hl+" = "#1e65ff"; # matched characters on the selected row
        info = "#d8d0e8"; # text.muted
        prompt = "#fc1a70"; # red accent
        pointer = "#fc1a70"; # the "> " marker -- red accent, hard to miss
        marker = "#a4e400"; # multi-select marker -- green accent
        spinner = "#1e65ff";
        header = "#702ef3"; # purple accent
        border = "#3e364f"; # core.border
      };
    };

    # -------------------------------------------------------------------------
    # Directory Listing
    # -------------------------------------------------------------------------
    lsd = {
      enable = true;
      enableZshIntegration = true;
    };

    # -------------------------------------------------------------------------
    # Directory Navigation
    # -------------------------------------------------------------------------
    zoxide = {
      enable = true;
      enableZshIntegration = true;

      # Replace `cd` with zoxide
      options = [
        "--cmd cd"
      ];
    };

    # -------------------------------------------------------------------------
    # File Manager
    # -------------------------------------------------------------------------
    yazi = {
      enable = true;
      enableZshIntegration = true;
    };

    # -------------------------------------------------------------------------
    # File Colors
    # -------------------------------------------------------------------------
    vivid = {
      enable = true;
      enableZshIntegration = true;

      activeTheme = "molokai";

      themes.molokai = ./custom-molokai.yml;
    };

    # -------------------------------------------------------------------------
    # Development Environment
    # -------------------------------------------------------------------------
    direnv = {
      enable = true;
      enableZshIntegration = true;

      # Automatically load Nix development environments
      nix-direnv.enable = true;
    };

    # -------------------------------------------------------------------------
    # Shell History
    # -------------------------------------------------------------------------
    atuin = {
      enable = true;
      enableZshIntegration = true;
    };
  };
}
