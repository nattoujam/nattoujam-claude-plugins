#!/usr/bin/env bash
# PreToolUse(Bash): 使い捨ての python heredoc を止める。理由コメント付きなら通す。
set -uo pipefail

cmd=$(jq -r '.tool_input.command // ""')

printf '%s\n' "$cmd" | grep -Eq '(^|[;&|(]|\$\()[[:space:]]*python[0-9.]*[[:space:]]+-[[:space:]]*<<' || exit 0
printf '%s\n' "$cmd" | grep -Eq '^[[:space:]]*#[[:space:]]*(why|理由)[:：]' && exit 0

jq -nc --arg r '使い捨て処理での python heredoc は止めている。次のどちらかで再実行すること:
1. jq / awk / rg / sed で書き直す(推奨)
2. コマンドで書くとパイプや中間の表現を重ねて無理に組むことになり、処理をユーザーが読み取れなくなるなら、その理由をコマンドの先頭行に「# 理由: …」として1行添える(例: 多段の状態管理、浮動小数点の数値計算、複雑なデータ構造の変換)。jq で書けるネストした JSON の抽出や、awk で書ける 1 回の合計は当たらない。この行はユーザーが Python を使った理由をコマンドから分かるためのもので、hook を通すための形式ではない。理由が書けなければ 1 で書き直す' \
  '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
