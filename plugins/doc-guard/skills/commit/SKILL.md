---
name: commit
description: Create a git commit following the repository's own commit rules first, then the user's rules for timing and commit messages. Load this BEFORE running git commit, including when the user asks to commit in other words ("コミットして", "commit this").
---

# コミットを作る

この作業で守るもの: 後で履歴を読む人が、diff から読み取れないことをメッセージから得られること。書き方をリポジトリが決めていれば、そちらに従う。

## リポジトリのルールを先に探す

コミットの前に、そのリポジトリがコミットのルールを決めていないかを探す。CLAUDE.md、CONTRIBUTING.md、commitlint などの設定、`.gitmessage` が当たる。決めているものはそちらに従い、この skill の同じ事柄の節は使わない。

件名の書式(prefix の形、言語)を決めた文書が無ければ、直近の `git log` に揃える。

## 検査を通ってからコミットする

コミットには、doc-guard の検査を通った記述だけを入れる。検査は応答を終えるときに走るので、.md やコメントを追加・変更したターンではコミットしない。同じターンでコミットを頼まれたら、検査の後にコミットすることを伝えて応答を終える。

## 本文

@${CLAUDE_PLUGIN_ROOT}/criteria/message.md

会話で指定された attribution 行(`Co-Authored-By:` など)は末尾に付ける。基準の対象には含めない。

## コミットの直前に確かめること

本文を1行ずつ読み、基準の「書かないもの」に当たる行を消してから `git commit` する。
