#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
export PATH="$PWD/tests/fake-claude:$PATH" XDG_STATE_HOME="$work"
log=$work/claude-hooks/llm-runs.jsonl

# shellcheck source=../plugins/doc-guard/scripts/lib.sh
. plugins/doc-guard/scripts/lib.sh
out=$(doc_guard_claude_p test-session contract-test --tools "" <<< "input")

if [ "$(printf '%s' "$out" | jq -r '.result')" != "[]" ]; then
  echo "llm-log-contract: claude の出力がそのまま返っていない" >&2
  exit 1
fi
if [ "$(wc -l < "$log")" -ne 1 ]; then
  echo "llm-log-contract: llm-runs.jsonl に 1 行だけ書かれていない" >&2
  exit 1
fi
if ! jq -e '
    .v == 1
    and .session_id == "test-session"
    and .source == "doc-guard:contract-test"
    and (.ts | type) == "string"
    and (.cost_usd | type) == "number"
    and (.usage.output_tokens | type) == "number"
    and (.models | type) == "array"' "$log" > /dev/null; then
  echo "llm-log-contract: ログの形が違う: $(cat "$log")" >&2
  exit 1
fi
