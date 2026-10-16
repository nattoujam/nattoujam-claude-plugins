---
name: instruction-criteria
description: Criteria for writing instructions read by Claude. Load this BEFORE adding or editing CLAUDE.md, CLAUDE.local.md, AGENTS.md, SKILL.md, or any .md file of a rule, subagent, command, output style, or prompt.
---

# Claude への指示文書の基準

<!-- criteria: agent -->

## Claude への指示文書の基準(CLAUDE.md・CLAUDE.local.md・AGENTS.md・SKILL.md と、.claude/・agents/・commands/・skills/・output-styles/・prompts/ 配下の .md と、~/.claude/ から symlink で指されている .md)

読み手は Claude です。セッションの開始時や該当する作業の前に読み込み、指示として従います。書いた人に意図を聞き返せません。

指示の理由は、書かれていないルールの場面へ Claude が一般化する手がかりになるので、書いてよいものに入ります。

### 書かないもの

- history: その文書や指示そのものの変更履歴(「以前は」「〜に変更した」「v2 から」「移行済み」「旧ルールでは」など)。指示の理由として挙げる過去の事例は history ではない
- vague: 満たしたかを確かめられない指示(「適切に」「きれいに」「必要に応じて」「気をつける」で、何をすれば満たすかが書かれていないもの)
- copy: 正本(コード、設定ファイル、ほかの指示文書、`--help` の出力、外部の公式ドキュメント)にある内容の書き写しで、正本が変わると古くなるもの(ファイル一覧、オプション一覧、設定値の一覧など)。正本の場所を指す一文は copy ではない
- example: 指示に当てはまる例だけを 2 つ以上並べ、紛らわしいが当てはまらない例を周辺の行にも置いていないもの。Claude は例どうしの意図しない共通点(同じ種類のコンポーネント、同じディレクトリなど)を指示の範囲と取り違えるため

### 書いてよいもの

上のどれにも当てはまらないものだけです。

- 何をする・しないの指示と、その対象になるコマンド・パス・ファイル
- 指示の理由: そのルールが要る理由、守らないと起きること、その仕組み、過去に起きた事例と損失の規模
- 指示の良い例・悪い例
- 指示の範囲を決める例: 文面だけでは範囲が決まらない語に添える、当てはまる例と、紛らわしいが当てはまらない例の組
