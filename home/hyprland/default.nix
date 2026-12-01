{ config, lib, ... }:

let
  cfg = config.matuz.hyprland;

  monitorType = lib.types.submodule {
    options = {
      name = lib.mkOption {
        type = lib.types.str;
        description = ''
          Output name as reported by `hyprctl monitors` (for example `DP-1`).
          An empty string matches every output that has no rule of its own.
        '';
      };
      mode = lib.mkOption {
        type = lib.types.str;
        default = "preferred";
        description = "Resolution and refresh rate, for example `1920x1080@120Hz`, or `preferred`.";
      };
      position = lib.mkOption {
        type = lib.types.str;
        default = "auto";
        description = "Layout position: `0x0`, `1920x0`, `auto`, `auto-right`, `auto-left`, ...";
      };
      scale = lib.mkOption {
        type = with lib.types; oneOf [ int float str ];
        default = 1;
        description = "Scale factor, or `auto`.";
      };
      transform = lib.mkOption {
        type = lib.types.ints.between 0 7;
        default = 0;
        description = "Rotation: 0 normal, 1 = 90°, 2 = 180°, 3 = 270° (vertical monitor).";
      };
    };
  };

  monitorRule = m:
    "hl.monitor(${lib.generators.toLua { } ({
      output = m.name;
      inherit (m) mode position scale;
    } // lib.optionalAttrs (m.transform != 0) { inherit (m) transform; })})\n";

  fallback = {
    name = "";
    mode = "preferred";
    position = "auto";
    scale = "auto";
    transform = 0;
  };

  monitorsLua =
    "-- Generated from matuz.hyprland.monitors. Rules for outputs that are not\n"
    + "-- connected are ignored, so optional monitors can stay listed.\n\n"
    + lib.concatMapStrings monitorRule (cfg.monitors ++ lib.optional cfg.fallbackMonitor fallback);
in
{
  options.matuz.hyprland = {
    monitors = lib.mkOption {
      type = lib.types.listOf monitorType;
      # DP-1 and DP-2, side by side, when they exist.
      default = [
        { name = "DP-1"; position = "0x0"; }
        { name = "DP-2"; position = "auto-right"; }
      ];
      description = ''
        Monitor rules. A listed output that is not connected is simply ignored.
      '';
    };

    fallbackMonitor = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Add a catch-all rule so any output without its own rule is enabled at
        its preferred mode and placed automatically.
      '';
    };

    includeWorkspaceRules = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Pin workspaces 1-5 to DP-1, DP-2 and HDMI-A-1 (the original
        workstation). Leave off unless your monitors use those names.
      '';
    };
  };

  config.wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";

    extraLuaFiles = {
      programs = ./programs.lua;
      envs = ./envs.lua;
      settings = ./general.lua;
      keybinds = ./keybinds.lua;
      windowrules = ./windowrules.lua;
      layerrules = ./layerrules.lua;
      misc = ./misc.lua;
      monitors = monitorsLua;
    } // lib.optionalAttrs cfg.includeWorkspaceRules {
      workspaces = ./workspaces.lua;
    };
  };
}
