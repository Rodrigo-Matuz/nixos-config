{ config, lib, pkgs, ... }:

{
  imports = [
    ./claude.nix
  ];

  # Claude Code configuration
  #
  # See claude.nix for the full option reference.
  my.claude = {
    enable = true;

    # CLI tools Claude Code calls from the shell.
    extraPackages = with pkgs; [
      git
      ripgrep
      nodejs
    ];

    # ~/.claude/settings.json
    settings = {
      # Capable and cheap enough for everyday work. Switch per session with
      # /model opus when a task needs deeper reasoning.
      model = "sonnet";
      # Commit and PR attribution is left at Claude Code's default. The old
      # `includeCoAuthoredBy` key is deprecated in favour of `attribution`.
      permissions = {
        allow = [
          "Bash(git status)"
          "Bash(git diff:*)"
          "Bash(rg:*)"
        ];
        deny = [
          "Read(./.env)"
          "Read(./secrets/**)"
        ];
      };
    };

    # ~/.claude/CLAUDE.md
    memory = ''
      - I use NixOS / Home Manager; prefer nix-shell or flakes over global installs.
      - Keep answers short.
    '';

    # ~/.claude/commands/<name>.md
    commands = {
      nix-check = ''
        Run `nix flake check` in the current directory and explain any failures.
      '';
    };
  };
}
