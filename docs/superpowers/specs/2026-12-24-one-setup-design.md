# One setup for every machine: design

Status: reviewed, waiting for the owner's approval. Date: 2026-12-24.

## Intent

Keep every app, tool and setting in one place, so another macOS or Linux machine gets the same setup as the owner's Mac.
Two repos, two jobs:

- `qmpwwsd/dotfiles`: imperative setup, for machines **without** Nix. Rebuilt with chezmoi and Homebrew.
- `qmpwwsd/nixos`: declarative setup, for machines **with** Nix. Only its macOS part is updated to match the Mac.

Why: on 2026-12-24 the Mac was set up by hand from the nixos repo. Neither repo describes the real Mac any more.

## Goals

1. One command sets up a new machine: `sh -c "$(curl -fsLS https://get.chezmoi.io)" -- init --apply qmpwwsd`.
2. The same terminal tools and settings on macOS and Linux.
3. Setup never loses a setting: existing files are backed up before the first change. Later runs ask before they replace a
   file that was edited on the machine.
4. A short, documented way to save a change made on a machine, and to see what differs from the repo.

## Non-goals

- Applying either repo to the owner's Mac. It keeps running as it is; Nix is not installed on it.
- Changing the NixOS laptop (`dws`), apart from the icon fix named in part 2.
- Sharing one copy of the settings between the two repos. A shared setting is changed in both.
- Moving app data, logins, shell history or databases.

## Anti-goals (a failure even if it works)

- Removing an app, or replacing a setting, that the owner didn't list.
- A key, token, password, private project name or home path in either public repo.
- Breaking work that is running on the Mac.

## Approaches

| | Trade-off |
|---|---|
| **A. chezmoi + Brewfile (picked)** | One command, copies files, templates for system differences. One new tool to learn. |
| B. Repair the current scripts + stow | Direct edits through links. More shell code to maintain, and it already broke unnoticed. |
| C. Ansible | Powerful. Too heavy for one person's machines. |

The owner picked A on 2026-12-24. They had already chosen copied files over links.

## Part 1: `dotfiles`

### Layout

```
.chezmoiroot                 -> "home"
home/.chezmoi.toml.tmpl      asks once: Git name, Git email, install desktop apps?
home/.chezmoiexternal.toml   tmux plugin manager (tpm)
home/dot_config/...          fish, starship.toml, ghostty, tmux, nvim, yazi, mise, bat, gomi, lazygit, atuin
home/dot_zshrc.tmpl  dot_zprofile.tmpl  dot_zsh_plugins.txt  dot_gitconfig.tmpl
home/dot_local/bin/          default-shell, js-debug, lldb-dap, copilot-language-server
home/.chezmoiscripts/        numbered install scripts (below)
packages/Brewfile.core       terminal tools, macOS and Linux
packages/Brewfile.desktop    apps: casks on macOS, Flatpak on Linux
justfile                     save, apply, drift, test
tests/                       container and temporary-HOME checks
README.md                    how to use it
```

The old `home/`, `packages/` and `scripts/` content is deleted; Git history keeps it.

### Tool groups

- **core**, every machine: every formula in `brew list --installed-on-request` on the Mac, except those under "Left out"
  (`brew leaves` misses fish, tmux and fzf), plus `uv`, which is installed without Homebrew today. Formulas that exist only
  on macOS go in an `if OS.mac?` block.
- **desktop**, only when the owner answers yes: the casks installed today, plus Zed, Zen, Claude and MongoDB Compass, which
  are installed without Homebrew today. App Store apps are listed in the README, not installed. Orca and ClaudeUsage are
  listed there too: the Homebrew cask named `orca` is a different program.
- **Linux desktop**: Flatpak for apps that have one (Discord, Telegram, Obsidian, Spotify, DBeaver, Insomnia, Zen, Chrome).
  Apps without one are listed in the README. The builder checks every Flatpak id.

Left out: asdf and oh-my-posh (replaced), python@3.12 (uv manages Python). Also not installed, but listed in the README:
Claude Code (its own installer), qmd, gloomberb and bmad-board.

### What the scripts do, in order

0. Before chezmoi writes anything: copy every existing file it would change to `~/.config-backup/<date-time>/` and print the
   folder. Needed because chezmoi replaces files it has never written without asking. If the copy fails, setup stops.
1. Linux only: install the base packages Homebrew needs, with `apt` (Debian, Ubuntu) or `dnf` (Fedora). Another system stops
   with a clear message.
2. Install Homebrew if it is missing.
3. `brew bundle` for core, then desktop if chosen. Runs again only when a Brewfile changes. Never uses `brew bundle cleanup`.
4. `mise install`: Node 25.8.1, Go 1.26.1, pnpm 10.32.1 and the two npm language servers. The Rust stable toolchain through
   rustup, then `pay-respects` with `cargo install --locked`.
5. Plugins: fisher (`fish_plugins`), tpm, `ya pkg install`, Neovim `Lazy! restore` from `lazy-lock.json`.
6. Neovim debug tools: debugpy in its own Python environment, and js-debug v1.151.0 with its checksum checked.
7. Print the manual steps: `default-shell fish`, sign in to 1Password, `gh auth login`, App Store apps.

A failed step stops the run and names the step. Running it again continues from there.

### System differences

Templates cover: the Homebrew folder (`/opt/homebrew`, `/home/linuxbrew/.linuxbrew`), macOS-only Ghostty lines, `default-shell`
(`dscl` or `getent`), `lldb-dap` (Xcode or the system's), the Copilot binary's platform folder, and Yazi's opener (`open` or
`xdg-open`). Ghostty takes `↑ ↓ ↕` from Menlo on macOS; on Linux the line is left out.

### Everyday use

- `just save`: copy changed settings from this machine into the repo and show the diff. It never commits.
- `just apply`: show the diff, ask, then apply.
- `just drift`: list settings that differ, listed tools that are missing, and installed tools that are not listed. Read-only.

### Private data

- Git name and email are asked for at setup, not stored.
- Never added: `~/.ssh`, `gh`, Raycast, GitHub Copilot and Atuin login data, shell history, `.env` files, and scripts that
  belong to a private project.
- The private names to search for live in `~/.config/dotfiles-private-names` on the Mac, never in the repo. CI runs gitleaks
  only.
- The old commits carry a work email address, public since they were pushed. History is not rewritten: that needs a force push.
- `gitleaks` and a search for home paths and private project names must pass before every commit.

## Part 2: the macOS part of `nixos`

Changes only `modules/darwin`, `hosts/qmpwwsd`, `modules/home-manager/hosts/qmpwwsd`, the nix-homebrew block of `flake.nix`,
and the icon fix.

1. **Homebrew never removes anything:** `cleanup = "none"` instead of `"zap"`. `upgrade` and `autoUpdate` off, so applying a
   setting doesn't also upgrade apps.
2. **App list:** the same casks as Brewfile.desktop. Dropped from `brew.nix`: UTM, Firefox, Steam, Teams, Godot, Pixelorama,
   CleanMyMac, AppCleaner, Transmission, Plover, SF Symbols, mas. kitty goes from the Dock list; its shared config stays,
   because the laptop uses it.
3. **Tools:** the core list **replaces** the list in `pkgs.nix`, so the repo matches the Mac. Dropped: atac, redis, heroku,
   aichat, ollama, nh, fx, nil, typescript-language-server, oh-my-posh. Tools come from nixpkgs, or from Homebrew where
   nixpkgs has none. Third-party taps are allowed
   (`mutableTaps = true`), because nika comes from one.
4. **mise** on the Mac, with the same versions and with shims instead of `activate`: Claude Code copies PATH once, which
   would freeze one version.
5. **Settings that differ on the Mac** (Ghostty, tmux, fish, zsh, and the PATH lines in Neovim's `init.lua`) become Mac-only
   overrides under `hosts/qmpwwsd`. The shared files stay as they are, so the laptop doesn't change.
6. **Icons:** the blank ones in `shared/shell/starship.nix` and `shared/nvim/config/lua/plugins/ui/dashboard.lua`. These files
   are shared, so the laptop gets its icons back too.
7. **Window tools** (AeroSpace, SketchyBar, JankyBorders): files kept, switched off. They aren't used on the Mac today.
8. **Dock and computer name:** the Dock list becomes Ghostty, Zen, Chrome, Notion, Obsidian, Telegram, Mail. The fixed
   computer name `qmpwwsd` is removed, so applying the repo doesn't rename the Mac.

## Checks

| Check | Passes when |
|---|---|
| Compare with the Mac | `chezmoi diff` against the real home shows no difference, except files listed with a reason |
| Existing settings kept | apply to a temporary home that already has a different `.zshrc`: the old one is in the backup folder |
| Fresh macOS home | apply to a temporary home: fish and zsh start without errors |
| Fresh Linux | an Ubuntu container runs the setup for core, twice; the second run changes nothing |
| Shells and editor | fish, zsh, tmux, Neovim and Yazi start with these settings in the container |
| Private data | gitleaks and the name search find nothing |
| nixos | `nix flake check` lint passes, and both `qmpwwsd` and `dws` evaluate (in a Nix container; the Mac stays without Nix) |
| nixos laptop unchanged | the `dws` result differs only by the icon files |

CI in `dotfiles`: lint and the Linux container check on every push.

Limits: the desktop group, Fedora and a full macOS install can't be tested on this Mac without changing it. The README says so.

## Order and approval

1. `dotfiles` on branch `feat/chezmoi`, then `nixos` on branch `feat/macos-sync`.
2. The owner sees the diff and check results, then approves each commit, push and merge separately.

## Left to the builder

File names inside `.chezmoiscripts`, test script structure, and how `just drift` prints its list.
