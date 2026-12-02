{ inputs, pkgs, ... }:

let
  # Mesa from the SAME nixpkgs Vicinae is built with. Vicinae ships with its
  # own pinned nixpkgs (older glibc), but by default libglvnd loads the
  # system Mesa from /run/opengl-driver, which is linked against the newer
  # system glibc (needs GLIBC_2.43) -- that dlopen fails and Vicinae logs
  # "EGL not available", falling back to software rendering (which can't
  # draw the grid selection outline). Pointing libglvnd at a glibc-matched
  # Mesa fixes it without rebuilding Vicinae (inputs.nixpkgs.follows was
  # tried and breaks: its `numen` dependency fails to link under a newer
  # libstdc++). Comes from cache.nixos.org, no local compile.
  vicinaePkgs = inputs.vicinae.inputs.nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  vicinaeMesa = vicinaePkgs.mesa;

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
    version = "unstable-2026-12-02d";
    src = pkgs.fetchFromGitHub {
      owner = "Rodrigo-Matuz";
      repo = "vicinae-jerry";
      rev = "96ca747945167b7de785a335dbac777e06d99b3c";
      hash = "sha256-8NGvPXvflJVZj5Pu2qCwG1VbzbDm/cEZjOANofCvgv4=";
    };
  };

in
{

  imports = [
    inputs.vicinae.homeManagerModules.default
  ];

  programs.vicinae = {
    enable = true;

    # Upstream Vicinae + one local QML patch: grid captions (anime title and
    # "Ep. x / y") use the list selection text colors when their cover is
    # selected. Upstream always draws them in text.muted and the theme has
    # no key for it. Built with Vicinae's own pinned nixpkgs, so only Vicinae
    # itself compiles locally; all its dependencies stay cached.
    # Drop the patch if upstream adds grid selection text colors.
    package = inputs.vicinae.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./patches/grid-selection-text.patch ];
    });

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

        # GPU rendering via a glibc-matched Mesa (see vicinaeMesa above).
        # Do NOT reintroduce QT_QUICK_BACKEND=software -- that was the old
        # workaround and it hides the grid selection outline.
        __EGL_VENDOR_LIBRARY_FILENAMES = "${vicinaeMesa}/share/glvnd/egl_vendor.d/50_mesa.json";
      };
    };
  };
}
