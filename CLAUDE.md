# CLAUDE.md

## plugin のスクリプトから claude -p を呼ぶとき

`claude -p` は直接書かず、`plugins/doc-guard/scripts/lib.sh` の `doc_guard_claude_p` を通して呼ぶ。`--no-session-persistence` の `claude -p` はトランスクリプトを残さないので、このラッパーが `claude-analysis record llm-run` に渡す結果が、hook による 5h 利用枠の消費を数える唯一の記録になる。ログの形は claude-analysis が決めるので、ラッパーでは結果を加工せずにそのまま渡す。直接呼ぶと、その消費は分析側で出どころ不明になる。

doc-guard 以外の plugin で必要になったら、ラッパーを doc-guard の外へ出すかをユーザーに確認する。`tests/no-direct-claude-p.sh` は lib.sh 以外の呼び出しを失敗にする。

## テスト

`tests/*.sh` は `.githooks/pre-commit` からコミットのたびに走る。clone した直後は `git config core.hooksPath .githooks` を実行して有効にする。
