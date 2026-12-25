# dotfiles

My terminal, editor and apps on macOS and Linux, set up with one command. No Nix needed.
For NixOS and Macs with Nix, see [nixos](https://github.com/qmpwwsd/nixos).

## Set up a machine

```sh
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- init --apply --source ~/dotfiles qmpwwsd
```

It asks for your Git name, your email and whether to install desktop apps, and for your password when the
system needs it. If it stops, run the same command again: it continues.

On macOS, run `xcode-select --install` first: setup needs `git`.

| System | What you get |
|---|---|
| macOS | Terminal tools, settings, desktop apps |
| Ubuntu, Debian, Fedora | Terminal tools, settings, desktop apps through Flatpak |
| A server | Terminal tools and settings: answer no to desktop apps |

Other Linux systems stop with a message.

**Your existing settings are safe:** before the first change they are copied to `~/.config-backup/<date-time>/`.
Setup never uninstalls anything.

## Everyday use

The repo is in `~/dotfiles`. Run these there:

| Command | What it does |
|---|---|
| `just save` | Copies settings you changed on this machine into the repo |
| `just edit ~/.zshrc` | Opens the repo's version of a file |
| `just apply` | Shows what would change, asks, then changes it |
| `just drift` | Shows differences and missing tools |
| `just test` | Runs the quick checks |

Some files differ per system (`.zshrc`, `.zprofile`, `.gitconfig` and the main fish, tmux, Zellij, Ghostty, Yazi and Neovim
files). `just save` can't copy those: change them with `just edit`. Add a new file with `chezmoi add <file>`.

- **Add a tool:** one line in `packages/Brewfile.core`.
- **Add an app:** one line in `packages/Brewfile.desktop`.
- **Get changes on another machine:** `chezmoi update`.

## What's inside

| Folder | What it holds |
|---|---|
| `packages/` | What gets installed |
| `home/` | The settings. `dot_zshrc` becomes `~/.zshrc`; `.tmpl` files differ per system |
| `home/.chezmoiscripts/` | The install steps, in order |
| `tests/` | The checks |

- **Shells:** fish and zsh with the same prompt and tools. `to-zsh` and `to-fish` switch one terminal;
  `default-shell fish` or `default-shell zsh` switches for good.
- **Terminal:** Ghostty's first window opens Zellij. tmux is still there, with the same keys and colors. The first time,
  Zellij asks to allow two plugins: click the bar and press `y`; press `Ctrl+h` and then `y`.
- **Languages:** mise installs Node, Go and pnpm; rustup installs Rust; uv handles Python.

## Not installed by setup

- [Claude Code](https://code.claude.com/docs), qmd, gloomberb and bmad-board
- App Store apps: Xcode, 1Password for Safari, Grammarly for Safari
- [Orca](https://github.com/stablyai/orca) (Homebrew's `orca` is a different program) and ClaudeUsage
- On Linux: 1Password, Docker, Ghostty, ngrok and Notion, which have no official Flatpak. Use their own install pages.
- Mac-only apps, on Linux: AlDente, eul, Keka, KeyCastr, Raycast, Shottr
