# nattoujam-claude-plugins

自作の [Claude Code](https://code.claude.com) skill / plugin を配布する個人用マーケットプレイスです。

## 依存

- `bash` と `jq` — hook を含むプラグイン（`doc-guard` / `dev-guide` / `shell-guard`）に必要です
- `git` — `doc-guard` と `dev-guide` に必要です
- `claude-analysis`（任意）— 入っていると、`doc-guard` と `dev-guide` がレビューで使った `claude -p` の消費を記録します。無くても同じように動きます

## セットアップ

```
/plugin marketplace add https://github.com/nattoujam/nattoujam-claude-plugins
/plugin install doc-guard@nattoujam-claude-plugins
/plugin install dev-guide@nattoujam-claude-plugins
```

プラグインは 1 つずつ、どの順にでも入れられます。

hook や output style を含むプラグイン（`doc-guard` / `dev-guide` / `shell-guard` / `mopu`）は、インストール後に Claude Code を再起動すると有効になります。

### `~/.claude` の設定

`home/` 配下の CLAUDE.md・rules・skill・statusline を `~/.claude` に symlink します。`~/.claude` に同じ名前の実ファイルがあるものは、上書きせずに飛ばします。

```
./install.sh
```

外すときは `./uninstall.sh` を実行します。`home/` を指している symlink だけを消します。

## 収録プラグイン

`doc-guard` と `dev-guide` の hook は、追加・変更した記述をレビューし、不要なものを差し戻します。対象ごとに別の基準でレビューし、そのターンで対象が変わったときだけ動きます。`~/.claude/` 配下、scratchpad、`/tmp` は検査しません。

- `doc-guard` — .md の文書をレビューする hook と、その基準のスキル
  - README・設計ログなど人が読む文書: 変更した行をレビューします。文書の目的と読み手に合わせて、利用者向け・記録文書（設計ログ・ADR・CHANGELOG など）の基準を使い分けます。記録文書では、経緯と理由を書いてよいものとして扱います。基準はスキル `doc-criteria`。利用者向けの記述は README.md に、Claude Code 向けの記述は CLAUDE.md に書かせ、`docs/` には文書を作らせません。README.md を書く/整理するスキル `readme-policy` も含みます
  - CLAUDE.md・rules・SKILL.md など Claude への指示文書: 変更したファイル全体を、Claude Code 組み込みの prompt-audit と合わせて監査します。基準はスキル `instruction-criteria`。同じ監査はスキル `instructions-audit` で手動でも実行できます
- `dev-guide` — コードを書くときのスキルと、コメントをレビューする hook
  - コード・設定ファイルのコメント: 変更した行をレビューします。基準はスキル `comment-criteria`
  - コードの構造とテストデータ: スキル `coding-principles`。TypeScript の関数の書き方はスキル `typescript`
  - コミット: スキル `commit` の基準でコミットメッセージを書き、コミットします
  - PR: スキル `create-pr` が PR のタイトルと説明を示し、承認を得てから push して PR を作ります
- `shell-guard` — Bash の危ない書き方を止める hook
  - 使い捨ての `python - <<EOF` を止めます。コマンドの先頭行に `# 理由: …` があれば通します
  - プロセスを名前やパターンで止めるコマンド（`pkill`、`killall`、`pgrep` や `pidof` と同じコマンドでの `kill`）を止めます。PID を数字で書いた `kill` は通します
- `mopu` — 語尾「〜モプ」で数字を並べて押し通すキャラクター「モプ」の output style。`/output-style` で選びます

### doc-guard と dev-guide の検査対象から外す

.md 本文が成果物のリポジトリなど、検査が繰り返し誤検知するパスは、リポジトリ直下の `.doc-guard-ignore` に1行ずつ書くと外れます。`#` で始まる行はコメント、末尾の `/` と `**` はその配下すべてに一致します。リポジトリの中に clone した別のリポジトリのファイルにも、外側のリポジトリの `.doc-guard-ignore` が効きます。

```
# 抽出結果そのものなので段落検査を外す
semantic/
docs/adr/**
CHANGELOG.md
```

プロジェクトの `.claude/settings.json` の env で `DOC_GUARD_EXCLUDE="docs/adr/**:wiki/**"` を渡す方法も使えます。

## 開発者向け

### テスト

`tests/*.sh` をコミットのたびに走らせるには、clone した後に一度だけ次を実行します。テストが失敗するとコミットが止まります。

```
git config core.hooksPath .githooks
```

### 更新

インストールされたプラグインは、インストール時点のコミットのコピーです。このリポジトリを変更しても、以下を実行して再起動するまで各マシンには反映されません。

1. 変更したプラグインの `.claude-plugin/plugin.json` と `.claude-plugin/marketplace.json` の `version` を上げて push します
2. 各マシンで更新します

   ```
   claude plugin marketplace update nattoujam-claude-plugins
   claude plugin update <plugin>@nattoujam-claude-plugins
   ```

## ライセンス

MIT。[LICENSE](./LICENSE) を参照。
