#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

root=$PWD
status=0
while IFS= read -r link; do
  target=$(readlink -f "$link" || true)
  if [ -z "$target" ] || [ ! -e "$target" ]; then
    echo "plugin-symlinks: $link の参照先が無い" >&2
    status=1
  elif [[ $target != "$root"/* ]]; then
    echo "plugin-symlinks: $link がリポジトリの外を指している: $target" >&2
    status=1
  fi
done < <(find plugins -type l)
exit "$status"
