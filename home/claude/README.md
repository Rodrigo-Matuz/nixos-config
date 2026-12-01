# Claude Code

Home Manager module for [Claude Code](https://ClaudeCode.com), Anthropic's
agentic coding CLI.

It is a thin wrapper around the community `claude-code` package. It installs the
package, seeds a global `CLAUDE.md` memory file, a `settings.json`, and custom
slash commands, and exposes the configuration under the `my.claude` namespace so
it never clashes with Home Manager's own upstream
[`programs.claude-code`](https://nix-community.github.io/home-manager/function-docs/modules/modules.common.html#programs-claude-code)
module (should your Home Manager version have one).

## Files

- [`claude.nix`](claude.nix) — the option definitions and the Home Manager
  implementation.
- [`default.nix`](default.nix) — this module. It imports `claude.nix` and sets
  `my.claude.enable = true` with the defaults for this workstation.

## What it does

- Adds `claude-code` plus `git`, `ripgrep`, and `nodejs` to `home.packages`.
- Disables Claude Code's auto-updater (updates come from bumping the flake
  input instead).
- Exports the `claude` shell alias as `cc`.
- Writes `~/.claude/settings.json` from the `settings` option.
- Writes `~/.claude/CLAUDE.md` from the `memory` option.
- Writes `~/.claude/commands/<name>.md` from the `commands` option.

## Customization

Set `my.claude.enable = false` to disable it without removing the files. Override
any option in `default.nix` — for example, replace `sonnet` with a different
default model, or drop the `claude` shell alias by setting `shellAlias = null;`
inside the `my.claude` block.

## Notes

- The package is unfree in nixpkgs; this workstation's
  `nixpkgs.config.allowUnfree` is already enabled globally in
  [`home/matuz.nix`](../../home/matuz.nix).
- The module is active on the workstation. Move the folder to
  `home/optional/claude/` and rebuild to make it available to the installer
  instead.

Learn more: [Claude Code](https://ClaudeCode.com)
