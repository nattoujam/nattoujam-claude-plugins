---
name: readme-policy
description: Write, review, or restructure a README.md according to the user's README policy. Use when writing a README from scratch, when a README has grown too long and needs trimming, when deciding what belongs in the README versus CLAUDE.md, or when reviewing an existing one. Triggers on "READMEを書いて" / "READMEが長い" / "READMEを整理して" / "READMEに追記して" / "READMEをレビューして", and on questions about how much of an external service's setup procedure to document.
---

# README の書き方

この作業で守るもの: README を開いた利用者が、上から読むだけで「これは何か」「自分に要るか」「どう動かすか」の答えを得て、使っていて要る情報を探し回らずに見つけられること。

## 構成

利用者がどの README でも同じ場所を探せるように、次の順に並べる。

1. `# プロジェクト名` — H1 はこれだけ
2. 1〜3 行の説明 — 何をするものか。スクロールせずに読み切れること
3. デモ / スクリーンショット / 公開 URL（あれば）
4. `## 依存` — 実行に必要なものとバージョン下限
5. `## セットアップ` — コピペで動く最短手順
6. `## 使い方` — 最小の例から
7. `## 制限` — 既知の制約（あれば）
8. `## ライセンス` — 1 行 + LICENSE への相対リンク

手書きの目次は作らない。GitHub が見出しから outline を作る。

## 何をどこに書くか

書き始める前に、Skill ツールで `doc-guard:doc-criteria` を読み込む。各記述をその基準で判定し、「書かないもの」に当たる記述は消す。残った記述の行き先は doc-criteria の「書く場所」で決め、次の表で置く節を決める。

| 内容 | 行き先 |
|---|---|
| 踏み抜くと運用を誤る制約や罠 | README の `## 制限`。開発時にしか関わらないものは CLAUDE.md |
| 任意機能の設定（外部サービス連携など） | README の `## セットアップ` の `###` 節 |
| モジュールの責務、開発用のコマンド、検証手順、テストの回し方 | CLAUDE.md |
| 貢献手順、行動規範、脆弱性報告 | 共同開発しているリポジトリだけ、`CONTRIBUTING.md` / `CODE_OF_CONDUCT.md` / `SECURITY.md` |

## 文体

利用者が 1 文ごとに抱える量を減らすため、1 文を短くし、装飾しない。

- 理由を括弧に押し込まず、独立した文にする
- 「〜し、〜して、〜する」と 1 文に節を詰め込まず、文を切る
- 直前に出た主語・ファイル名・設定名は繰り返さない
- 受け身より能動で書く

| 冗長 | 簡潔 |
|---|---|
| 認証を一切持たない | 認証を持たない |
| 設定ファイルそのものではなく | 設定ファイルではなく |
| 同期は 5 分ごとに実行され、結果はログに記録される | 5 分ごとに同期する。結果はログに書く |

## 既存の README を整理するとき

1. 記述ごとに、「何をどこに書くか」で行き先を決める
2. Claude Code 向けの記述は CLAUDE.md へ移す。どちらの読み手にも当たらない記述は、消す理由と合わせてユーザーに示し、承認を得てから消す
3. 移した先も含め、「文体」に従って推敲する
4. 整理前の見出しのうち、README にも CLAUDE.md にも無いものを出し、承認を得て消したものだけかを照合する。

   ```bash
   git show HEAD:README.md | grep -E '^#{2,3} ' | sed 's/^#* //' | while IFS= read -r h; do
     grep -qF "$h" README.md CLAUDE.md 2>/dev/null || echo "GONE: $h"
   done
   ```
5. リンクを検証する。markdown リンクの参照先だけを抜き出して確かめる。素の URL を `grep` すると、表セルやコード中の例示 URL を拾って誤検知する。

   ```bash
   grep -hoE '\]\([^)]+\)' README.md | sed -e 's/^](//' -e 's/)$//' | sort -u |
   while read -r t; do
     case "$t" in
       http*) printf '%s  %s\n' "$(curl -sSL -o /dev/null -w '%{http_code}' --max-time 20 "$t")" "$t" ;;
       \#*)   ;;
       *)     [ -e "$t" ] && echo "OK   $t" || echo "MISS $t" ;;
     esac
   done
   ```
