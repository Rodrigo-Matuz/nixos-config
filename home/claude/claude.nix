# Home Manager module for Claude Code.
#
# Usage in any Home Manager config:
#   imports = [ ./claude.nix ];
#   my.claude.enable = true;
#
# It uses the "my.claude" namespace so it never clashes with Home Manager's
# own upstream `programs.claude-code` module, if your HM version has one.
{ config, lib, pkgs, ... }:

let
  cfg = config.my.claude;
  json = pkgs.formats.json { };
in
{
  options.my.claude = {
    enable = lib.mkEnableOption "Claude Code, Anthropic's agentic coding CLI";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.claude-code;
      defaultText = lib.literalExpression "pkgs.claude-code";
      description = "The Claude Code package to install.";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "with pkgs; [ git ripgrep nodejs ]";
      description = "Extra tools installed next to Claude Code (CLI tools, MCP server runtimes).";
    };

    settings = lib.mkOption {
      inherit (json) type;
      default = { };
      description = ''
        Contents of ~/.claude/settings.json. Leave empty to let Claude Code
        manage the file itself.
      '';
    };

    memory = lib.mkOption {
      type = lib.types.nullOr lib.types.lines;
      default = null;
      description = "Contents of ~/.claude/CLAUDE.md, the global instructions file.";
    };

    commands = lib.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      description = "Custom slash commands, written to ~/.claude/commands/<name>.md.";
    };

    agents = lib.mkOption {
      type = lib.types.attrsOf lib.types.lines;
      default = { };
      description = "Custom subagents, written to ~/.claude/agents/<name>.md.";
    };

    disableAutoUpdater = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Stop Claude Code from updating itself. The Nix store is read-only,
        so updates should come from bumping the flake inputs instead.
      '';
    };

    shellAlias = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "cc";
      description = "Short alias for `claude`. Set to null to skip it.";
    };
  };

  config = lib.mkIf cfg.enable {
    home = {
      packages = [ cfg.package ] ++ cfg.extraPackages;

      sessionVariables = lib.mkIf cfg.disableAutoUpdater {
        DISABLE_AUTOUPDATER = "1";
      };

      shellAliases = lib.mkIf (cfg.shellAlias != null) {
        ${cfg.shellAlias} = "claude";
      };

      file =
        lib.optionalAttrs (cfg.settings != { }) {
          ".claude/settings.json".source =
            json.generate "claude-settings.json" cfg.settings;
        }
        // lib.optionalAttrs (cfg.memory != null) {
          ".claude/CLAUDE.md".text = cfg.memory;
        }
        // lib.mapAttrs' (name: text:
          lib.nameValuePair ".claude/commands/${name}.md" { inherit text; })
          cfg.commands
        // lib.mapAttrs' (name: text:
          lib.nameValuePair ".claude/agents/${name}.md" { inherit text; })
          cfg.agents;
    };
  };
}
