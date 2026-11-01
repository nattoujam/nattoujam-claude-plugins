#!/usr/bin/env bash
set -uo pipefail

input=$(cat)
session=$(printf '%s' "$input" | jq -r '.session_id // "nosession"')
active=$(printf '%s' "$input" | jq -r '.stop_hook_active // false')

here=$(dirname "${BASH_SOURCE[0]}")
# shellcheck source=./lib.sh
. "$here/lib.sh"

state_dir=$(doc_guard_state_dir)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
retries=$(doc_guard_retry_count "$state_dir/$session.instruction.audit.retries" "$active")

doc_guard_turn_review_hunks "$session" | grep -a $'^\001' | cut -c2- | sed 's/ (.*)$//' | sort -u |
  while IFS= read -r path; do
    [ -f "$path" ] || continue
    [ "$(doc_guard_target "$path")" = instruction ] || continue
    root=$(git -C "$(dirname "$path")" rev-parse --show-toplevel 2>/dev/null) || root=$(dirname "$path")
    printf '%s\t%s\n' "$root" "$path"
  done > "$work/paths"
[ -s "$work/paths" ] || exit 0

strip_frontmatter() { awk 'NR == 1 && /^---$/ { fm = 1; next } fm && /^---$/ { fm = 0; next } !fm' "$1"; }
{
  strip_frontmatter "$here/../skills/instructions-audit/SKILL.md"
  echo
  strip_frontmatter "$here/../skills/instruction-criteria/SKILL.md"
} > "$work/system.md"

report=""
failed=""
while IFS= read -r root; do
  files=$(awk -F'\t' -v r="$root" '$1 == r { print $2 }' "$work/paths")
  history="$state_dir/$session.audit.$(printf '%s' "$root" | sha256sum | cut -d' ' -f1).history"
  touch "$history"
  hash=$( { cat "$work/system.md" "$history"; while IFS= read -r f; do printf '%s\n' "$f"; cat "$f"; done <<< "$files"; } | sha256sum | cut -d' ' -f1)
  cache="$state_dir/audit.$hash"
  if [ ! -f "$cache" ]; then
    prompt="対象: $(printf '%s' "$files" | paste -sd' ')
doc-guard:instruction-criteria は system prompt に含めてあるので、Skill ツールで読み込まなくてよい。
報告の最後の行に、指摘の総数を FINDINGS: <数> の形で書く。"
    if [ -s "$history" ]; then
      prompt+="

下の <previous> は、このセッションで以前に出した指摘。同じ箇所・同じ趣旨の指摘は、直っていなくても再び出さず、総数にも数えない。書き手は以前の指摘を読んだうえで、直すか残すかを決めている。

<previous>
$(cat "$history")
</previous>"
    fi
    out=$(cd "$root" && timeout "${DOC_GUARD_REVIEW_TIMEOUT:-280}" claude -p \
      --model "${DOC_GUARD_REVIEW_MODEL:-sonnet}" \
      --tools "Read,Grep,Glob,Skill" \
      --allowedTools "Read,Grep,Glob,Skill" \
      --settings '{"disableAllHooks": true, "outputStyle": "default"}' \
      --no-session-persistence \
      --system-prompt-file "$work/system.md" \
      --output-format json <<< "$prompt" 2>/dev/null)
    result=$(printf '%s' "$out" | jq -r '.result // empty' 2>/dev/null)
    if printf '%s\n' "$result" | grep -qE '^FINDINGS: [0-9]+$'; then
      printf '%s' "$result" > "$cache"
    else
      failed+="$files"$'\n'
      continue
    fi
  fi
  count=$(grep -E '^FINDINGS: [0-9]+$' "$cache" | tail -n1 | cut -d' ' -f2)
  if ((count > 0)); then
    findings=$(grep -vE '^FINDINGS: [0-9]+$' "$cache")
    report+="$findings"$'\n\n'
    printf '%s\n\n' "$findings" >> "$history"
  fi
done < <(cut -f1 "$work/paths" | sort -u)

[ -n "$report$failed" ] || exit 0

if [ -n "$failed" ]; then
  report+="次のファイルは監査を実行できませんでした(claude -p の失敗または応答の形式違い)。
$failed"
fi
header="指示文書の監査(${DOC_GUARD_REVIEW_MODEL:-sonnet})が次を指摘しました。指摘に沿って直してください。
指摘が誤りだと考える場合は、自分の判断で残さず、直さないまま応答を終えてください。未解決の指摘はユーザーに直接表示されます。同じ指摘を再び出すことはありません。"

last="$state_dir/$session.instruction.audit.last"
report_hash=$(printf '%s' "$report" | sha256sum | cut -d' ' -f1)

if ((retries >= DOC_GUARD_MAX_RETRIES)) || [[ $active == true && -f $last && $(cat "$last") == "$report_hash" ]]; then
  summary="doc-guard: 指示文書の監査の指摘が残ったまま応答が終わりました。"
  ((retries >= DOC_GUARD_MAX_RETRIES)) && summary="doc-guard: 差し戻しが上限の${DOC_GUARD_MAX_RETRIES}回に達したので、指示文書の監査の次の指摘を残したまま応答を終えました。"
  jq -n --arg msg "$summary

$report" '{systemMessage: $msg}'
  exit 0
fi
printf '%s' "$report_hash" > "$last"

cat >&2 <<MSG
$header
$DOC_GUARD_REPORT_GUIDE

$report
MSG
exit 2
