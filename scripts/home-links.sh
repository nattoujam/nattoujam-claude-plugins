#!/usr/bin/env bash

home_links() {
  local root entry child
  root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/home"
  for entry in "$root"/*; do
    if [ -d "$entry" ]; then
      for child in "$entry"/*; do
        [ -e "$child" ] || continue
        printf '%s\t%s\n' "$child" "$HOME/.claude/${entry##*/}/${child##*/}"
      done
    else
      printf '%s\t%s\n' "$entry" "$HOME/.claude/${entry##*/}"
    fi
  done
}
