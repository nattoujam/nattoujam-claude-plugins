#!/usr/bin/env bash

DOC_GUARD_TARGETS="doc instruction"

doc_guard_linked_from_claude_home() {
  local path entry target
  path=$(readlink -f "$1") || return 1
  for entry in "$HOME"/.claude/{CLAUDE.md,CLAUDE.local.md,rules,agents,commands,skills,output-styles} \
    "$HOME"/.claude/{rules,agents,commands,skills,output-styles}/*; do
    [ -L "$entry" ] || continue
    target=$(readlink -f "$entry") || continue
    [ "$path" = "$target" ] && return 0
    case $path in "$target"/*) return 0 ;; esac
  done
  return 1
}

doc_guard_target() {
  local root rel
  doc_guard_is_doc "$1" || return 1
  if doc_guard_linked_from_claude_home "$1"; then
    echo instruction
    return
  fi
  root=$(git -C "$(dirname "$1")" rev-parse --show-toplevel 2>/dev/null)
  rel=$(printf '%s' "${1#"${root:-/}"/}" | tr '[:upper:]' '[:lower:]')
  case $(basename "$rel") in
    claude.md|claude.local.md|agents.md|skill.md) echo instruction; return ;;
  esac
  case /$rel in
    */.claude/*|*/agents/*|*/commands/*|*/skills/*|*/output-styles/*|*/prompts/*) echo instruction; return ;;
  esac
  echo doc
}

doc_guard_target_skill() {
  case $1 in
    instruction) echo instruction-criteria ;;
    doc) echo doc-criteria ;;
  esac
}
