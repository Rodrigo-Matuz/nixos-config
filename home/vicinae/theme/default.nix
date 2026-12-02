# Matuz Palette: a dark Vicinae theme
#
# Palette (shared with the rest of the desktop):
#   Background      #030a14     Red     #fc1a70
#   Surface         #010a17     Blue    #1e65ff
#   Raised surface  #001029     Purple  #702ef3
#   Hover           #073887     Orange  #ff4d00
#                               Yellow  #ffff87
#                               Green   #a4e400
# Window transparency (opacity 0.6 + blur) lives in Vicinae's settings.json.
#
# Vicinae limitation: grid captions (anime title + "Ep. x / y") are always
# drawn in `text.muted` and do NOT change on selection, so `muted` is chosen
# to read well everywhere rather than tuned for the selected cover.
#
# Returned as an attrset, imported by ../default.nix via
# `programs.vicinae.themes` -> ~/.local/share/vicinae/themes/matuz-palette.toml.

let
  bg = "#030a14";
  surface = "#010a17";
  raised = "#001029";
  hover = "#073887";

  red = "#fc1a70";
  blue = "#1e65ff";
  purple = "#702ef3";
  orange = "#ff4d00";
  yellow = "#ffff87";
  green = "#a4e400";

  fg = "#f2f6ff"; # near-white, slightly cool to sit on the navy surfaces
  muted = "#9fb6e6"; # Blue lifted toward white; secondary text + grid captions
in
{
  matuz-palette = {
    meta = {
      version = 1;
      name = "Matuz Palette";
      description = "Navy surfaces with the Matuz red/blue/purple accents";
      variant = "dark";
      inherits = "vicinae-dark";
    };

    colors = {
      core = {
        accent = blue;
        accent_foreground = "#ffffff";
        background = bg;
        foreground = fg;
        secondary_background = raised;
        border = { name = hover; opacity = 0.55; };
      };

      main_window = {
        border = { name = hover; opacity = 0.8; };
      };
      "main_window.footer" = {
        background = surface;
      };
      settings_window = {
        border = { name = hover; opacity = 0.8; };
      };

      accents = {
        inherit red blue purple orange yellow green;
        magenta = red;
      };

      shortcut = {
        border = { name = hover; opacity = 0.9; };
      };

      tooltip = {
        background = raised;
        border = hover;
        foreground = fg;
      };

      text = {
        default = fg;
        inherit muted;
        danger = red;
        success = green;
        placeholder = { name = muted; opacity = 0.5; };
      };

      "text.selection" = {
        background = blue;
        foreground = "#ffffff";
      };

      "text.links" = {
        default = blue;
        visited = purple;
      };

      input = {
        background = surface;
        border = { name = hover; opacity = 0.7; };
        border_focus = blue;
        border_error = red;
      };

      "button.primary" = {
        background = raised;
        foreground = fg;
      };
      "button.primary.hover" = {
        background = hover;
        foreground = "#ffffff";
      };
      "button.primary.focus" = {
        outline = blue;
      };

      # Lists: hover is a faint wash of the Hover blue, selection the full
      # Hover blue with white text and a yellow subtitle for a little pop.
      "list.item.hover" = {
        background = { name = hover; opacity = 0.35; };
        foreground = fg;
        secondary_foreground = muted;
      };
      "list.item.selection" = {
        background = { name = hover; opacity = 0.8; };
        foreground = "#ffffff";
        secondary_background = raised;
        secondary_foreground = yellow;
      };

      # Grid (anime covers): purple outline on hover, blue on selection.
      "grid.item" = {
        background = raised;
      };
      "grid.item.hover" = {
        outline = { name = purple; opacity = 0.9; };
      };
      "grid.item.selection" = {
        outline = blue;
      };

      scrollbars = {
        background = { name = blue; opacity = 0.35; };
        secondary_background = { name = hover; opacity = 0.3; };
      };

      loading = {
        bar = blue;
        spinner = red;
      };
    };
  };
}
