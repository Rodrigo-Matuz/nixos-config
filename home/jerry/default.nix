{ inputs, pkgs, ... }:

{
  # Jerry runs in the terminal with fzf. Its --rofi mode is not used: it calls
  # rofi with rofi-only options that Vicinae's dmenu mode cannot reproduce.
  #
  # Points at the Rodrigo-Matuz/jerry fork (flake input "jerry", pinned to
  # branch vicinae-backend) instead of upstream, for the headless
  # --search-json/--episodes-json/--stream-json/--play flags the Vicinae
  # "jerry" extension shells out to (see ../vicinae/default.nix,
  # https://github.com/Rodrigo-Matuz/vicinae-jerry). infoSupport already
  # pulls in jq, which those flags require; nothing else changes.
  home.packages = [
    (inputs.jerry.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      imagePreviewSupport = true; # cover previews in fzf (chafa)
      infoSupport = true; # anime details + headless --*-json flags (jq)
    })
  ];
}
