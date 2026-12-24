#!/usr/bin/env bash
# The package lists: no app without a yes, no duplicates, and (on a machine
# with Homebrew) every name exists.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
render() { # render <desktop true|false>
  chezmoi --source "$repo" --config /dev/null --config-format toml \
    --override-data "{\"brew\":\"/opt/homebrew\",\"desktop\":$1}" \
    execute-template <"$repo/home/.chezmoiscripts/run_onchange_before_30-packages.sh.tmpl"
}
if grep -q 'Brewfile.desktop' <<<"$(render false)"; then
  echo "desktop apps would be installed after a no" >&2
  exit 1
fi
grep -q 'Brewfile.desktop' <<<"$(render true)"
if grep -rn 'bundle cleanup\|--cleanup\|--zap' "$repo/home" "$repo/packages"; then
  echo "setup must never remove packages" >&2
  exit 1
fi
duplicates=$(cat "$repo"/packages/Brewfile.* | grep -E '^ *(brew|cask|flatpak) ' | sort | uniq -d)
[ -z "$duplicates" ] || { echo "listed twice: $duplicates" >&2; exit 1; }
if command -v brew >/dev/null; then
  sed -n 's/^ *brew "\([^/]*\)".*/\1/p' "$repo/packages/Brewfile.core" | xargs env HOMEBREW_NO_AUTO_UPDATE=1 brew info --json=v2 --formula >/dev/null
fi
echo "packages: all checks passed"
