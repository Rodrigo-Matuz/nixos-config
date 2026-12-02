# Matuz Palette: a dark Vicinae theme
#
# Palette (shared with the rest of the desktop):
#   Background      #050505     Red     #fc1a70
#   Surface         #101010     Blue    #1e65ff
#   Raised surface  #181818     Purple  #702ef3
#   Edge            #202020     Orange  #ff4d00
#   Hover (accent)  #073887     Yellow  #ffff87
#                               Green   #a4e400
# Window transparency (opacity 0.6 + blur) lives in Vicinae's settings.json.
#
# Grid captions (anime title + "Ep. x / y") use text.muted, and the selected
# cover's caption uses list.item.selection.{foreground,secondary_foreground}
# via the local QML patch in ../patches/grid-selection-text.patch.
#
# Returned as an attrset, imported by ../default.nix via
# `programs.vicinae.themes` -> ~/.local/share/vicinae/themes/matuz-palette.toml.

let
  # Black glass surfaces (the window itself is opacity 0.6 + blur, set in
  # settings.json); the navy Hover blue is kept only for highlights.
  bg = "#050505";
  surface = "#101010";
  raised = "#181818";
  edge = "#202020";
  hover = "#073887";

  red = "#fc1a70";
  blue = "#1e65ff";
  purple = "#702ef3";
  orange = "#ff4d00";
  yellow = "#ffff87";
  green = "#a4e400";

  fg = "#f2f2f2";
  muted = "#a3a3a3"; # neutral gray secondary text + unselected grid captions
in
{
  matuz-palette = {
    meta = {
      version = 1;
      name = "Matuz Palette";
      description = "Black glass with the Matuz red/blue/purple accents";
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
        border = edge;
      };

      main_window = {
        border = edge;
      };
      "main_window.footer" = {
        background = surface;
      };
      settings_window = {
        border = edge;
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
        border = edge;
        border_focus = blue;
        border_error = red;
      };

      "button.primary" = {
        background = raised;
        foreground = fg;
      };
      "button.primary.hover" = {
        background = edge;
        foreground = "#ffffff";
      };
      "button.primary.focus" = {
        outline = blue;
      };

      # Lists: hover is a faint wash of the Hover blue; selection is a deeper
      # wash with white text and a Blue subtitle. The patched grid view uses
      # the same two selection text colors for the selected cover's caption.
      "list.item.hover" = {
        background = { name = hover; opacity = 0.35; };
        foreground = fg;
        secondary_foreground = muted;
      };
      "list.item.selection" = {
        background = { name = hover; opacity = 0.65; };
        foreground = "#ffffff";
        secondary_background = raised;
        secondary_foreground = "#5c93ff"; # Blue lifted for contrast on the black glass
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
