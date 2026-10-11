#!/usr/bin/env bash
# PreToolUse(Bash): 名前やパターンでプロセスを止めるコマンドを止める。
# パターンはそのコマンドを実行するシェル自身の cmdline にも含まれるため、pkill -f は自分のシェルや、
# ユーザーが動かしている同名のプロセスに一致する。PID を確かめてから数字で kill させる
set -uo pipefail

# 単引用符の中は展開されず、rg や git commit -m に渡す文字列の中の pkill を誤検知するため外す
cmd=$(jq -r '.tool_input.command // ""' | sed "s/'[^']*'/''/g")
start='(^|[;&|(`]|\$\(|\b(sudo|xargs|exec|nohup|timeout [0-9.]+[smhd]?)[[:space:]]+)[[:space:]]*'

if printf '%s\n' "$cmd" | grep -Eq "${start}(pkill|killall)\\b"; then
  :
elif printf '%s\n' "$cmd" | grep -Eq '\b(pgrep|pidof)\b' && printf '%s\n' "$cmd" | grep -Eq "${start}kill\\b"; then
  :
else
  exit 0
fi

jq -nc --arg r 'プロセスを名前やパターンで止めるコマンド（pkill / killall、pgrep や pidof と同じコマンドでの kill）は禁止されている。パターンはこのコマンドを実行するシェル自身にも一致し、ユーザーが動かしている同名のプロセスも巻き込む。次の手順で止めること:
1. 対象の PID を特定する。起動時に $! で控えたもの、または pgrep -a などで一覧を出したもの（kill とは別のコマンドで実行する）
2. /proc/<PID>/cmdline や /proc/<PID>/environ で、止めたいプロセスであることを確かめる
3. kill <PID> を、PID を数字で書いて単独で実行する' \
  '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$r}}'
