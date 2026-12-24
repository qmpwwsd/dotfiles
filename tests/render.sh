#!/usr/bin/env bash
# Render the settings into a temporary home and check them. Installs nothing and
# deletes nothing: the temporary folder is left for the system to clean up.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
home="$tmp/home"
mkdir -p "$home" "$tmp/empty"
fails=0

check() { # check <name> <command...>
  local name=$1
  shift
  if "$@" >"$tmp/out" 2>&1; then
    echo "ok    $name"
  else
    echo "FAIL  $name"
    sed 's/^/      /' "$tmp/out" | head -20
    fails=$((fails + 1))
  fi
}

quiet() { # the command must succeed and print nothing on stderr
  if "$@" >/dev/null 2>"$tmp/err" && [ ! -s "$tmp/err" ]; then return 0; fi
  cat "$tmp/err"
  return 1
}

cz() {
  HOME="$home" XDG_CONFIG_HOME="$home/.config" chezmoi --source "$repo" --destination "$home" --no-tty "$@"
}

cz init --promptString "Git name=Test User,Git email=test@example.test" --promptBool "Install desktop apps too=false"
cz apply --exclude=scripts,externals
brew_dir=$(cz execute-template '{{ .brew }}')

no_leftovers() {
  ! grep -rnE '/Users/[a-z]|\{\{ *(\.brew|if|end|else)|<no value>' "$home" --exclude=chezmoi.toml --exclude-dir=lazygit
}
check "no home path or unrendered template" no_leftovers
check "Git email comes from the answers" grep -q 'email = test@example.test' "$home/.gitconfig"
check "parses: .zshrc" zsh -n "$home/.zshrc"
check "parses: .zprofile" zsh -n "$home/.zprofile"
while IFS= read -r f; do
  check "parses: ${f#"$home/"}" sh -n "$f"
done < <(find "$home/.local/bin" -type f)
while IFS= read -r f; do
  check "valid TOML: ${f#"$home/"}" python3 -c 'import sys,tomllib; tomllib.load(open(sys.argv[1],"rb"))' "$f"
done < <(find "$home/.config" -name '*.toml' -type f)

# A shell must start cleanly before any tool is installed.
bare="/usr/bin:/bin:/usr/sbin:/sbin"
sed "s#$brew_dir#/nonexistent#g" "$home/.zshrc" >"$tmp/zshrc"
check "zsh starts without the tools" quiet \
  env -i HOME="$tmp/empty" TERM=xterm-256color PATH="$bare" "$(command -v zsh)" -f -c "source '$tmp/zshrc'"
if command -v fish >/dev/null; then
  while IFS= read -r f; do
    check "parses: ${f#"$home/"}" fish -n "$f"
  done < <(find "$home/.config/fish" -name '*.fish' -type f)
  # Tab completion calls fish's own commands, so an alias must not replace one
  no_builtin_alias() {
    ! grep -E "^alias ($(fish --no-config -c 'builtin -n' | grep -E '^[a-z_]+$' | paste -sd'|' -)) " "$home/.config/fish/config.fish"
  }
  check "no fish alias replaces a built-in command" no_builtin_alias
  sed "s#$brew_dir#/nonexistent#g" "$home/.config/fish/config.fish" >"$tmp/config.fish"
  check "fish starts without the tools" quiet \
    env -i HOME="$tmp/empty" TERM=xterm-256color PATH="$bare" "$(command -v fish)" --no-config -i -c "source '$tmp/config.fish'"
fi

if [ "$fails" != 0 ]; then
  echo "render: $fails failed"
  exit 1
fi
echo "render: all checks passed"
