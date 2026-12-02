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
    version = "unstable-2026-12-01";
    src = pkgs.fetchFromGitHub {
      owner = "Rodrigo-Matuz";
      repo = "vicinae-jerry";
      rev = "e2e79d9ca881ce9f3a5889e6e4698c43a4d5194e";
      hash = "sha256-2w903ddg+61vC2c3ogJF3bFO8OLZaxQmD0a/RCVvFz8=";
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

        # Vicinae 0.29.0 aborts when its Qt Quick OpenGL backend cannot
        # create an EGL context on this Wayland session. Keep the launcher
        # usable with Qt's software scene-graph backend instead.
        QT_QUICK_BACKEND = "software";
      };
    };
  };
}
