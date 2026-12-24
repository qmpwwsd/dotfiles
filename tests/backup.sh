#!/usr/bin/env bash
# Existing settings must be saved before setup replaces them. Leaves its
# temporary folder for the system to clean up.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
home="$(mktemp -d)/home with space"
mkdir -p "$home/.config/fish"
echo '# mine' >"$home/.zshrc"
echo '# mine too' >"$home/.config/fish/config.fish"
cz() {
  HOME="$home" XDG_CONFIG_HOME="$home/.config" chezmoi --source "$repo" --destination "$home" --no-tty "$@"
}
cz init --promptString "Git name=Test User,Git email=test@example.test" --promptBool "Install desktop apps too=false"
# Only the backup script and the settings, in setup's order.
cz execute-template <"$repo/home/.chezmoiscripts/run_once_before_00-backup.sh.tmpl" >"$home/backup.sh"
bash "$home/backup.sh"
cz apply --exclude=scripts,externals

grep -qx '# mine' "$home"/.config-backup/*/.zshrc
grep -qx '# mine too' "$home"/.config-backup/*/.config/fish/config.fish
if grep -qx '# mine' "$home/.zshrc"; then
  echo "the new .zshrc was not written" >&2
  exit 1
fi
echo "backup: all checks passed"
