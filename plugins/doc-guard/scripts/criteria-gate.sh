#!/usr/bin/env bash
set -uo pipefail

input=$(cat)
event=$(printf '%s' "$input" | jq -r '.hook_event_name // ""')
session=$(printf '%s' "$input" | jq -r '.session_id // "nosession"')
# Claude Code はサブエージェント内の hook にも親と同じ session_id を渡すため。
agent=$(printf '%s' "$input" | jq -r '.agent_id // ""')

# shellcheck source=./lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
state_dir=$(doc_guard_state_dir)

loaded="$state_dir/$session${agent:+.$agent}.criteria"

if [ "$event" = PostToolUse ]; then
  skill=$(printf '%s' "$input" | jq -r '.tool_input.skill // ""')
  skill=${skill#doc-guard:}
  for target in comment doc instruction; do
    [ "$skill" = "$(doc_guard_target_skill "$target")" ] && : > "$loaded.$target"
  done
  exit 0
fi

path=$(printf '%s' "$input" | jq -r '.tool_input.file_path // ""')
[ -n "$path" ] || exit 0
doc_guard_skipped "$path" && exit 0
style=$(doc_guard_review_style "$path") || exit 0
target=$(doc_guard_target "$path")
[ -f "$loaded.$target" ] && exit 0

text=$(doc_guard_added_text "$input") || exit 0
printf '%s\n' "$text" | awk -v style="$style" "$DOC_GUARD_AWK_LIB"'
  { t = trim($0) }
  style == "doc" && t != "" { hit = 1 }
  style != "doc" && is_comment($0, style) { hit = 1 }
  END { exit !hit }
' || exit 0

skill=$(doc_guard_target_skill "$target")
jq -n --arg skill "$skill" '{hookSpecificOutput: {
  hookEventName: "PreToolUse",
  permissionDecision: "deny",
  permissionDecisionReason: "この書き込みの前に、Skill ツールで doc-guard:\($skill) を読み込んでください。読み込んだら、その基準に沿ってこの書き込みをやり直してください。"
}}'
