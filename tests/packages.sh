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

# One failed desktop app must not stop the steps after this one; a failed
# terminal tool must. A stand-in for brew fails for the list named in $FAIL.
stub=$(mktemp -d)
mkdir -p "$stub/bin"
cat >"$stub/bin/brew" <<'STUB'
#!/bin/sh
case "$*" in
  *shellenv*) echo "export PATH='$(dirname "$0"):$PATH'" ;;
  "list --formula tldr") exit 1 ;;
  *"$FAIL"*) exit 1 ;;
esac
STUB
chmod +x "$stub/bin/brew"
render true | sed "s#/opt/homebrew#$stub#g" >"$stub/packages.sh"
out=$(FAIL=Brewfile.desktop bash "$stub/packages.sh" 2>&1) || { echo "a failed app stopped the setup" >&2; exit 1; }
grep -q 'could not be installed' <<<"$out"
if FAIL=Brewfile.core bash "$stub/packages.sh" >/dev/null 2>&1; then
  echo "a failed terminal tool went unnoticed" >&2
  exit 1
fi
echo "packages: all checks passed"
