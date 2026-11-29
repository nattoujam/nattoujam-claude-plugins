---
name: typescript
description: How to define functions in TypeScript. Load this BEFORE writing or editing TypeScript (.ts, .tsx) code.
paths:
  - "**/*.ts"
  - "**/*.tsx"
---

# TypeScript

## 関数の定義

名前を付けてモジュールに置く関数は `function` 宣言で書く。コールバックとして渡す無名関数はアロー関数で書く。関数の中に入れ子で置く関数は、どちらで書いてもよい。
プロジェクトをまたいで関数の書き方を揃えるため、Google TypeScript Style Guide の Functions 節に合わせる。

モジュールに置く名前付き関数をアロー関数で書いてよいのは、変数に関数型の注釈を付けるときだけ。

- `const compareByDate: Comparator<Video> = (a, b) => ...` は、型注釈で引数と戻り値の型を決めているのでアロー関数でよい
- `const sampleVideo = (id: number) => ...` は、型注釈が無いので `function sampleVideo(id: number)` と書く

`const f = function () {}` のような、`function` キーワードを使った関数式は書かない。例外は `this` を束縛し直す必要がある場合と generator だけで、この 2 つはアロー関数で書けない。
