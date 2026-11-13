#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

# 呼び出しは -p の後に行の継続・オプション・引数・リダイレクトが続く。メッセージ文中の「claude -p の失敗」は拾わない。
hits=$(grep -rnE --include='*.sh' "claude[[:space:]]+(-p|--print)([[:space:]]*(\\\\\$|--|\"|'|<)|\$)" plugins \
  | grep -v '^plugins/doc-guard/scripts/lib.sh:' || true)
if [ -n "$hits" ]; then
  echo "no-direct-claude-p: claude -p は doc_guard_claude_p を通して呼ぶ:" >&2
  printf '%s\n' "$hits" >&2
  exit 1
fi
