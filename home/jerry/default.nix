{ inputs, pkgs, ... }:

{
  # Jerry runs in the terminal with fzf. Its --rofi mode is not used: it calls
  # rofi with rofi-only options that Vicinae's dmenu mode cannot reproduce.
  home.packages = [
    (inputs.jerry.packages.${pkgs.stdenv.hostPlatform.system}.default.override {
      imagePreviewSupport = true; # cover previews in fzf (chafa)
      infoSupport = true; # anime details (jq)
    })
  ];
}
