#!/usr/bin/env bash
# Full setup of the terminal tools in a clean Ubuntu container. Needs Docker and
# takes a while. The container is removed at the end; your machine isn't touched.
set -euo pipefail
repo=$(cd "$(dirname "$0")/.." && pwd)
docker run --rm --name "dotfiles-test-$$" -v "$repo:/repo:ro" ubuntu:24.04 bash /repo/tests/container-inside.sh
