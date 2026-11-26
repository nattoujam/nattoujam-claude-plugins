#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/bin"
cat > "$work/bin/claude-analysis" <<EOF
#!/usr/bin/env bash
printf '%s\n' "\$*" > "$work/args"
cat > "$work/stdin"
EOF
chmod +x "$work/bin/claude-analysis"

# shellcheck source=../plugins/doc-guard/scripts/lib.sh
. plugins/doc-guard/scripts/lib.sh
expected=$(tests/fake-claude/claude < /dev/null)

out=$(PATH="$PWD/tests/fake-claude:$work/bin:$PATH" doc_guard_claude_p test-session contract-test --tools "" <<< "input")
if [ "$out" != "$expected" ]; then
  echo "llm-log-contract: claude の出力がそのまま返っていない" >&2
  exit 1
fi
if [ "$(cat "$work/args")" != "record llm-run --source doc-guard:contract-test --session test-session" ]; then
  echo "llm-log-contract: claude-analysis に渡した引数が違う: $(cat "$work/args")" >&2
  exit 1
fi
if [ "$(cat "$work/stdin")" != "$expected" ]; then
  echo "llm-log-contract: claude-analysis に claude の出力がそのまま渡っていない" >&2
  exit 1
fi

rm "$work/bin/claude-analysis"
out=$(PATH="$PWD/tests/fake-claude:$work/bin:/usr/bin:/bin" doc_guard_claude_p test-session contract-test --tools "" <<< "input")
if [ "$out" != "$expected" ]; then
  echo "llm-log-contract: claude-analysis が無いと claude の出力が返らない" >&2
  exit 1
fi
