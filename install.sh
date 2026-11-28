#!/usr/bin/env bash
set -euo pipefail

. "$(dirname "${BASH_SOURCE[0]}")/scripts/home-links.sh"

home_links | while IFS=$'\t' read -r src dest; do
  if [ -L "$dest" ]; then
    [ "$(readlink "$dest")" = "$src" ] && continue
    unlink "$dest"
  elif [ -e "$dest" ]; then
    echo "skip (not a symlink): $dest" >&2
    continue
  fi
  mkdir -p "$(dirname "$dest")"
  ln -s "$src" "$dest"
  echo "link: $dest -> $src"
done
