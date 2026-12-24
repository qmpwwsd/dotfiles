# Everyday commands. Run `just` to list them.
cz := "chezmoi --source " + quote(justfile_directory())

_default:
    @just --list

# Copy settings you changed on this machine into the repo, then show the result
save:
    {{ cz }} re-add
    @git status --short
    @git diff --stat
    @echo "Still different (these files are templates: change them with 'just edit <file>'):"
    @{{ cz }} status --exclude=scripts

# Open the repo's version of a settings file, for example: just edit ~/.zshrc
edit file:
    {{ cz }} edit {{ quote(file) }}

# Show what would change on this machine, ask, then change it
apply:
    #!/usr/bin/env bash
    set -euo pipefail
    {{ cz }} --no-pager diff
    read -rp "Apply this? [y/N] " answer
    [ "$answer" = y ] || { echo "Nothing changed."; exit 0; }
    {{ cz }} apply

# Show differences between this machine and the repo. Changes nothing
drift:
    @{{ cz }} --no-pager status --exclude=scripts
    @brew bundle check --verbose --no-upgrade --file=packages/Brewfile.core || true

# Quick checks. `just test-container` runs the full setup in Ubuntu
test:
    bash tests/render.sh
    bash tests/backup.sh
    bash tests/packages.sh
    bash tests/nvim-secrets.sh

# Full setup in a clean Ubuntu container (needs Docker, slow)
test-container:
    bash tests/container.sh
