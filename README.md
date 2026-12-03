# 内部設計書

ソフトウェア工学 グループ課題の内部設計書（LaTeX）です。

## 担当

| 担当者 | ファイル | 画像フォルダ | 内容 |
|---|---|---|---|
| 大峯 | `chapters/class-omine.tex` | `chapters/images/omine/` | クラス図 |
| あや | `〇〇` | `〇〇` | 〇〇 |
| 〇〇 | `〇〇` | `〇〇` | 〇〇 |

## フォルダ構成

```
internal-design-docs/
├── I-design.tex          ← メイン（\input を並べるだけ。コンパイルする人以外触らない）
├── chapters/             ← 各自のファイル
│   ├── omine.tex
│   ├── aya.tex
│   ├── xxxx.tex
│   └── images/           ← 画像ファイル
│       ├── omine/        ← 画像も人ごとにフォルダを分ける
│       ├── aya/
│       └── xxxx/
└── .gitignore
```
## ルール

- 自分のファイルと自分の画像フォルダ以外は編集しない
- `I-design.tex` を変更したいときは、担当者に相談する
- ラベルには自分の名前を付ける（例：`\label{fig:omine-class}`）
- 画像はPNG、ファイル名は半角英数字と `_` のみ
- mainに直接pushしない。自分のブランチからPRを出し、1人の承認を得てからマージする

# 作業の流れ

## コマンドでやる場合

VS Codeのターミナル（`Ctrl + @`、またはメニューの「ターミナル」→「新しいターミナル」）でコマンドを実行します。

### １．作業を始めるたびに

```bash
# 1. mainに移動して最新を取る
git switch main
git pull

# 2. mainから新しいブランチを作って移動する
git switch -c 自分の名前/作業内容

ブランチ名の例：`omine/class-diagram`、`aya/sequence`

同じ名前のブランチは作れないので、作業ごとに内容がわかる名前を付けてください。

```bash
git switch main
git pull
git switch 自分のブランチ名
git merge main
```

### ２．作業が終わったら

```bash
# 1. 変更したファイルを確認する
git status

# 2. 自分のファイルと画像だけを追加する
git add chapters/自分の名前.tex chapters/images/自分の画像ファイル/画像

# 3. 変更内容を書いてコミットする
git commit -m "〇〇の説明を追加"

# 4. GitHubに送る
git push -u origin 自分の名前
```

2回目以降の push は `git push` だけで大丈夫です。

### Pull Requestを出す

1. GitHubのリポジトリのページを開く
2. 上に出る「Compare & pull request」ボタンを押す
3. タイトルと内容を書いて「Create pull request」を押す
4. メンバーに承認してもらう
5. 承認されたら「Merge pull request」を押してマージする

### 困ったとき

| 状況 | コマンド |
|---|---|
| 今どのブランチにいるか確認したい | `git branch` |
| 変更したファイルを確認したい | `git status` |
| 間違えて add したファイルを取り消したい | `git restore --staged ファイル名` |
| コミットの履歴を見たい | `git log --oneline` |
