# Jerry

Installs [jerry](https://github.com/justchokingaround/jerry), a terminal anime
player with AniList syncing. It searches, plays through mpv, and remembers your
progress.

- Run `jerry`, or `ani` in zsh, and pick a title in the fzf list.
- Cover previews and details use `chafa` and `jq`, both included.
- The rofi menu (`--rofi`) is not set up. Jerry calls rofi with options that
  Vicinae's dmenu mode does not support, so a Vicinae launcher would need a
  wrapper that Jerry's updates could break.

Jerry's own settings live in `~/.config/jerry/jerry.conf`; Home Manager does not
touch that file. The first AniList login happens when you run `jerry`.

The module is active on the workstation and can be selected in a portable
profile.
