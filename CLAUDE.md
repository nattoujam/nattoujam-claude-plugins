# CLAUDE.md

## plugin のスクリプトから claude -p を呼ぶとき

`claude -p` は直接書かず、`shared/scripts/lib.sh` の `doc_guard_claude_p` を通して呼ぶ。`--no-session-persistence` の `claude -p` はトランスクリプトを残さないので、このラッパーが `claude-analysis record llm-run` に渡す結果が、hook による 5h 利用枠の消費を数える唯一の記録になる。ログの形は claude-analysis が決めるので、ラッパーでは結果を加工せずにそのまま渡す。直接呼ぶと、その消費は分析側で出どころ不明になる。

`tests/no-direct-claude-p.sh` は lib.sh 以外の呼び出しを失敗にする。

## plugin の間で共有するファイル

複数の plugin の hook で使うスクリプト・prompt・基準は `shared/` に置き、各 plugin の直下の `shared` を `../../shared` への symlink にする。`shared/` の中のファイルは、`<plugin>/shared/` に置かれる前提でパスを書く。直す場所を 1 か所にしたまま、どの plugin も単体で入れて動くようにするため。marketplace の中を指す symlink は、plugin が cache に複製されるときに中身ごと複製される。

`shared/scripts/lib.sh` は、ファイルの種類ごとに記述をどう取り出すか（文書とみなす拡張子、言語ごとのコメントの書式）を決める。そのうちどれを扱い、どの基準を当てるかは各 plugin の `scripts/target.sh` で決め、`shared/` には置かない。plugin どうしの対象の境界を、各 plugin の中だけで直せるようにするため。`shared/` のスクリプトが、渡された対象の種類で処理を変えるのは当たらない。

## README の依存に「任意」と書いたコマンドを呼ぶとき

plugin は、README の `## 依存` で任意としたコマンド（`claude-analysis` など）が無い環境でも、有るときと同じ判定・出力を返すようにする。このマーケットプレイスは公開していて、任意のコマンドを入れていないマシンにも plugin が入る。hook は終了コードと stdout で Claude Code に結果を返すため、任意のコマンドのエラーや出力が漏れると、そのまま hook の失敗や誤ったブロックになる。

- 呼び出しは stdout と stderr を捨て、`|| true` で終了コードを無視する。`lib.sh` の `doc_guard_claude_p` が `claude-analysis` を呼ぶ箇所が例
- 呼び出しを足したら、そのコマンドを PATH から外して hook の出力が変わらないことを確かめるテストを `tests/` に足す。`tests/llm-log-contract.sh` の後半が例
- 必須の依存（`jq`・`git` など）はこの対象外。無ければ hook は動かないので、`|| true` で握りつぶさない
- 任意の依存を新しく呼ぶときは、先に README の `## 依存` に任意として足す

## テスト

`tests/*.sh` は `.githooks/pre-commit` からコミットのたびに走る。clone した直後は `git config core.hooksPath .githooks` を実行して有効にする。
