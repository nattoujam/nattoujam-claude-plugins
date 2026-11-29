---
name: create-pr
description: Draft a pull request title and description, show them to the user, and push and create the pull request with gh only after the user approves. Load this BEFORE running gh pr create, including when the user asks for a PR in other words ("PR出して", "open a pull request").
---

# PR を作る

この作業で守るもの: レビューする人が、diff から読み取れないことを説明から得られることと、参加者に通知が届く PR の作成をユーザーが決めること。

## 1. リポジトリのルールと差分を確かめる

そのリポジトリが PR のルールを決めていないかを探す。CLAUDE.md、CONTRIBUTING.md、`.github/pull_request_template.md` が当たる。決めているものはそちらに従う。テンプレートがあれば、説明はその見出しに沿って書く。

base はユーザーが指定したブランチ、指定がなければ `gh repo view --json defaultBranchRef` のデフォルトブランチにする。
`git log <base>..HEAD` と `git diff <base>...HEAD` で、PR に入るコミットと変更を確かめる。

## 2. タイトルと説明を書く

@${CLAUDE_PLUGIN_ROOT}/criteria/message.md

閉じる Issue があれば `Closes #<番号>` を書く。
説明の末尾は、会話で指定された attribution 行で終える。

## 3. ユーザーの承認を得る

タイトル、説明の全文、push するブランチ、base をユーザーに示し、承認を待つ。
承認されるまで `git push` も `gh pr create` も実行しない。PR を作るとリポジトリの参加者に通知が届き、後から消しても通知は取り消せない。

直しを頼まれたら書き直して、もう一度全文を示す。承認は示した文面に対するもので、文面を変えたら承認を取り直す。

## 4. PR を作る

承認された説明を scratchpad のファイルに Write で書き、次を実行する。upstream が無いブランチだけ `-u` で push する。

```
git push -u origin <branch>
gh pr create --base <base> --title "<title>" --body-file <file>
```

作った PR の URL をユーザーに伝える。
