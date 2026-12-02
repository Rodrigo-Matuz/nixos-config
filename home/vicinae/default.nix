{ inputs, pkgs, ... }:

let
  hyprKeybinds = inputs.vicinae.lib.${pkgs.stdenv.hostPlatform.system}.mkVicinaeExtension {
    pname = "hypr-keybinds";
    name = "hypr-keybinds";
    version = "unstable-2026-07-02";
    src = pkgs.fetchFromGitHub {
      owner = "vicinaehq";
      repo = "extensions";
      rev = "5d1d31a698d5ac0b25b7391fcce3d920cd9c552e";
      hash = "sha256-u9QmD1FnLf+64o60L4ldx81m88eeK5/EgNYTEAt9qIo=";
    } + "/extensions/hypr-keybinds";
  };

  # Anime search/browse/play extension, backed by the jerry fork declared in
  # ../jerry/default.nix (headless --search-json/--episodes-json/--play).
  # Source: https://github.com/Rodrigo-Matuz/vicinae-jerry
  jerryAnime = inputs.vicinae.lib.${pkgs.stdenv.hostPlatform.system}.mkVicinaeExtension {
    pname = "vicinae-jerry";
    name = "jerry";
    version = "unstable-2026-12-02c";
    src = pkgs.fetchFromGitHub {
      owner = "Rodrigo-Matuz";
      repo = "vicinae-jerry";
      rev = "0cb8a0047eae3914c4e322f26f9ea9448e8334fc";
      hash = "sha256-uliOF/r/mdG84IEh7biVbrTxw8kjnkQxu4nc7DO/5cE=";
    };
  };

in
{

  imports = [
    inputs.vicinae.homeManagerModules.default
  ];

  programs.vicinae = {
    enable = true;

    # Declarative Hyprland keybind viewer (search for "Show Hyprland Keybinds")
    # and the anime search extension (search for "Search Anime"). jerryBinaryPath
    # preference defaults to "jerry" and is resolved via PATH, so no extra
    # wiring is needed beyond having the jerry package in home.packages
    # (see ../jerry/default.nix) -- just set it once in Vicinae's extension
    # preferences UI if it ever needs to point elsewhere.
    extensions = [ hyprKeybinds jerryAnime ];

    # Theme declared in ../theme/default.nix (matuz-palette).
    themes = import ./theme/default.nix;

    systemd = {
      enable = true;
      autoStart = true;

      environment = {
        USE_LAYER_SHELL = "1";

        # Vicinae aborts/degrades (confirmed: "EGL not available", tested
        # live on v0.29.0 and v0.29.1) when its Qt Quick OpenGL backend
        # cannot create an EGL context on this Wayland/AMD session -- not a
        # stale workaround, still reproduces. Known side effect: custom
        # QSGMaterialShader-based UI (grid selection/hover outlines, see
        # SourceBlendRect in vicinae's source) silently doesn't render under
        # software rendering, since the software scene graph backend has no
        # path for custom shaders. List-item selection (plain fill rects)
        # is unaffected. Revisit if the underlying EGL/Wayland setup ever
        # changes (e.g. a Mesa/driver update, or switching compositors).
        QT_QUICK_BACKEND = "software";
      };
    };
  };
}
