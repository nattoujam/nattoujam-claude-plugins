#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/scripts/home-links.sh"

home_links | while IFS=$'\t' read -r src dest; do
  [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ] || continue
  unlink "$dest"
  echo "unlink: $dest"
done
