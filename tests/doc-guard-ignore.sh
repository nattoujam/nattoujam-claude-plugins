#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

outer=$work/pack
git init -q "$outer"
printf 'sources/\n' > "$outer/.doc-guard-ignore"
mkdir -p "$outer/wiki" "$outer/sources/some-mod/docs" "$outer/vendor/tool/notes"
git init -q "$outer/sources/some-mod"
git init -q "$outer/vendor/tool"
printf 'notes/\n' > "$outer/vendor/tool/.doc-guard-ignore"
git init -q "$work/alone"

# shellcheck source=../shared/scripts/lib.sh
. plugins/doc-guard/shared/scripts/lib.sh

status=0
expect() {
  local want=$1 path=$2 cwd=$3 got=reviewed
  (cd "$cwd" && doc_guard_ignored "$path") && got=ignored
  if [ "$got" != "$want" ]; then
    echo "doc-guard-ignore: $path が $want ではなく $got になった（cwd: $cwd）" >&2
    status=1
  fi
}

for cwd in "$outer" "$outer/sources/some-mod"; do
  expect ignored "$outer/sources/some-mod/docs/guide.md" "$cwd"
  expect ignored "$outer/sources/some-mod/README.md" "$cwd"
  expect reviewed "$outer/wiki/page.md" "$cwd"
  expect ignored "$outer/vendor/tool/notes/memo.md" "$cwd"
  expect reviewed "$outer/vendor/tool/README.md" "$cwd"
  expect reviewed "$work/alone/README.md" "$cwd"
done
exit "$status"
