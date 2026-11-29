#!/usr/bin/env bash

DOC_GUARD_TARGETS="comment"

doc_guard_target() {
  doc_guard_comment_style "$1" >/dev/null || return 1
  echo comment
}

doc_guard_target_skill() {
  case $1 in
    comment) echo comment-criteria ;;
  esac
}
