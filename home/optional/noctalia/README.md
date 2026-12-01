# Noctalia shell

A saved Noctalia shell configuration with the Matuz dark palette, wallpaper
support, and monitor-specific bar placement.

It is an optional module: the workstation uses Caelestia instead, and the
portable installer refuses to enable both. The `noctalia` flake input is
declared and locked in [`flake.nix`](../../../flake.nix) and is only evaluated
when this module is selected.

The local palette is [`palettes/Matuz.json`](palettes/Matuz.json). The monitor
names (`DP-1`, `DP-2`, `HDMI-A-1`) belong to the original workstation; review
them before using this on another computer.

Learn more: [noctalia-shell](https://github.com/noctalia-dev/noctalia-shell)
