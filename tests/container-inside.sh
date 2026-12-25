#!/usr/bin/env bash
# Runs inside the container started by container.sh.
set -euo pipefail
if [ "$(id -u)" = 0 ]; then
  apt-get update -q >/dev/null
  DEBIAN_FRONTEND=noninteractive apt-get install -y -q sudo curl git ca-certificates >/dev/null
  useradd -m -s /bin/bash tester
  echo 'tester ALL=(ALL) NOPASSWD:ALL' >/etc/sudoers.d/tester
  exec sudo -iu tester bash /repo/tests/container-inside.sh
fi

step() { echo "=== $(date +%T) $*"; }
# A copy with its own history, so setup clones it as it would from GitHub.
cp -R /repo "$HOME/src"
cd "$HOME/src"
if [ -e .git ]; then mv .git "$HOME/old-git"; fi
git init -q -b master
git add -A
git -c user.name=t -c user.email=t@example.test commit -qm test
cd "$HOME"
echo '# mine' >"$HOME/.zshrc"

step "install chezmoi"
sh -c "$(curl -fsLS https://get.chezmoi.io)" -- -b "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
setup() {
  chezmoi init --apply --no-tty \
    --promptString "Git name=Test User,Git email=test@example.test" \
    --promptBool "Install desktop apps too=false" "$HOME/src"
}

step "first run, stopped after 3 minutes on purpose"
if timeout 180 bash -c "$(declare -f setup); setup"; then echo "it finished before the stop"; fi
step "second run continues"
setup
grep -qx '# mine' "$HOME"/.config-backup/*/.zshrc

step "a further run changes nothing"
again=$(chezmoi apply --no-tty 2>&1)
[ -z "$again" ] || { echo "it did something: $again"; exit 1; }
left=$(chezmoi status)
[ -z "$left" ] || { echo "still different: $left"; exit 1; }

step "tools start in both shells"
brew=/home/linuxbrew/.linuxbrew/bin
check='node --version && go version && pnpm --version && nvim --version | head -1 && yazi --version && tmux -V && zellij --version && starship --version | head -1'
"$brew/fish" -l -i -c "$check"
zsh -l -i -c "$check"
[ "$(zsh -l -c 'node --version')" = v25.8.1 ]
out=$("$brew/fish" -l -i -c exit 2>&1)
[ -z "$out" ] || { echo "fish prints at start: $out"; exit 1; }
out=$("$brew/nvim" --headless '+lua vim.cmd("messages")' +qa 2>&1)
[ -z "$out" ] || { echo "nvim prints at start: $out"; exit 1; }
"$brew/tmux" -L test -f "$HOME/.config/tmux/tmux.conf" new-session -d
"$brew/tmux" -L test kill-server
"$brew/zellij" setup --check | grep 'CONFIG FILE.*Well defined' >/dev/null
echo "container: all checks passed"
