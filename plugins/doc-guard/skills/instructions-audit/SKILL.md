---
name: instructions-audit
description: Audit Claude instruction files (CLAUDE.md, CLAUDE.local.md, AGENTS.md, and .md files under .claude/ such as rules, skills, agents, commands, output styles) as whole files, combining Claude Code's built-in prompt-audit with instruction-criteria, and report findings without editing them. Use when the user asks to review or take stock of rules or CLAUDE.md, e.g. "rulesをレビューして" / "CLAUDE.mdを見直して" / "指示文書の棚卸し". Unlike the Stop hook, which only sees changed lines, this checks whole-file problems such as identifiers that no longer exist and overlap with other instruction files.
---

# 指示文書の監査

指示文書をファイル全体で読み、Stop hook の差分レビューでは拾えない問題を報告する。差分レビューは変更した行しか見ないので、コードが変わって古くなった記述や、別のファイルとの重複には気づけない。

ファイルは書き換えない。直すかどうか、どちらの文書に寄せるかはユーザーが決める。

## 対象

- 引数でパスを渡されたら、そのファイルまたはディレクトリ配下の .md だけを対象にする
- 渡されなければ、カレントのリポジトリの `CLAUDE.md`・`CLAUDE.local.md`・`AGENTS.md`・`.claude/` 配下の .md を対象にする
- `~/.claude/CLAUDE.md` と `~/.claude/rules/` は重複・矛盾の比較相手として読む。ユーザーが対象に含めない限り、これら自体への指摘は出さない

## 手順

1. Skill ツールで `claude-api` を、引数 `prompt-audit <対象のパス>` で呼び、その手順どおりに監査する。`/doctor prompt-audit` と同じ Claude Code 組み込みの監査で、対象モデルに合わない書き方、存在しないパスやコマンド、指示文書どうしの矛盾を見る。呼べなかったときは、報告の冒頭にそう書いて次へ進む
2. Skill ツールで `doc-guard:instruction-criteria` を読み込み、基準にする
3. 対象を 1 ファイルずつ読み、prompt-audit が見ない次の種類に当たる記述を探す

| 種類 | 当たるもの | 確かめ方 |
|---|---|---|
| history・vague・copy・example | 基準の「書かないもの」 | 基準の文面と照らす |
| stale | 名指ししたコードの識別子(関数・コンポーネント・prop・型の名前)が、今のリポジトリにない。過去の事例として名指ししたものも含む | Grep で探し、見つからないことを確かめる。消えた名前を残すと、Claude が存在しないものを探したり、同じ名前で作り直したりする |
| duplicate | 別の指示文書(比較相手を含む)と同じ指示 | 片方だけ直されると矛盾に変わる |
| unmatched-paths | `paths` frontmatter のパターンに一致するファイルが 1 つもない | Glob で確かめる。一致するファイルがないルールは読み込まれない |

## prompt-audit と基準が食い違うとき

instruction-criteria に従い、prompt-audit の指摘は報告から外す。prompt-audit は Claude Code に同梱された汎用の監査で、instruction-criteria はこのユーザーが決めた基準だから。食い違いは次の 2 つ。

- prompt-audit は、過去の事例・Issue や PR の番号を「履歴の語り」として消す対象にする。instruction-criteria は、指示の理由として挙げる過去の事例と損失の規模を書いてよいものにしている。ただし、もう存在しない識別子を名指しした事例は stale として報告する
- prompt-audit は、内容が一致している重複を残す。こちらは duplicate として報告する

## 報告

prompt-audit の指摘と手順 3 の指摘を合わせ、ファイルごとに表で出す。prompt-audit が出す変更案は適用せず、表の「直す案」に移す。

| 行 | 種類 | 記述の抜粋 | 根拠 | 直す案 |
|---|---|---|---|---|

- 種類は、prompt-audit の指摘なら `prompt-audit: <Group と行の名前>` とする
- 根拠には、Grep の結果や重複先の `path:line` を書く。根拠を示せない指摘は出さない
- 指摘のないファイルは「指摘なし」の 1 行にする
- 最後に、種類ごとの件数を出す
