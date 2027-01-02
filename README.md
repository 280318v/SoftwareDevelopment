# でんサポ（SoftwareDevelopment）

ソフトウェア工学グループ課題「でんサポ」の実装用リポジトリです。

## 開発環境

| 項目 | 使用技術 |
|---|---|
| フロントエンド | Flutter 3.50.4 / Dart 3.14.4 |
| UIライブラリ | material_ui |
| バックエンド | Python 3.12 / Django REST Framework |
| データベース | PostgreSQL 16 |
| コンテナ管理 | Docker Compose |
| エディタ | VS Code |
| バージョン管理 | Git / GitHub |
| 動作確認 | Google Chrome / Microsoft Edge |

Pythonのライブラリは backend/requirements.txt、
Flutterのライブラリは frontend/pubspec.lock で管理します。

## ディレクトリ構成

```
SoftwareDevelopment/
├── frontend/          # Flutter Web
│   ├── lib/
│   ├── test/
│   ├── web/
│   └── pubspec.yaml
├── backend/           # Django REST Framework
│   ├── config/
│   ├── manage.py
│   ├── Dockerfile
│   ├── requirements.txt
│   └── .dockerignore
├── compose.yaml
├── .env.example
├── .gitignore
└── README.md
```

## 1. 事前準備

以下のソフトウェアをインストールしてください。

- Git
- Visual Studio Code
- Docker Desktop
- WSL 2（Windowsのみ）
- Flutter SDK 3.50.4
- Google Chrome または Microsoft Edge

PythonやPostgreSQLはDocker内で管理するため、
PCに直接インストールする必要はありません。

Android StudioもWeb開発では不要です。

## 2. リポジトリのクローン

```bash
git clone https://github.com/280318v/SoftwareDevelopment.git
cd SoftwareDevelopment
```

## 3. 環境変数の初期設定

.env.exampleを参考に、自分専用の.envを作成してください。
既に.envがある場合は上書きしないでください。

### Windows（PowerShell）

```powershell
if (-not (Test-Path .env)) {
    $dbPassword = [guid]::NewGuid().ToString("N")
    $secretKey = [guid]::NewGuid().ToString("N") + [guid]::NewGuid().ToString("N")

@"
POSTGRES_DB=densapo
POSTGRES_USER=densapo
POSTGRES_PASSWORD=$dbPassword
DJANGO_SECRET_KEY=$secretKey
DJANGO_DEBUG=1
AI_MODE=mock
"@ | Set-Content -Path .env -Encoding ascii
}
```

### Mac（ターミナル）

```bash
if [ ! -f .env ]; then
cat > .env <<EOF
POSTGRES_DB=densapo
POSTGRES_USER=densapo
POSTGRES_PASSWORD=$(openssl rand -hex 16)
DJANGO_SECRET_KEY=$(openssl rand -hex 32)
DJANGO_DEBUG=1
AI_MODE=mock
EOF
fi
```

.envはGitHubにアップロードしないでください。

以下のコマンドで除外対象になっていることを確認してください。

```bash
git check-ignore .env
```

## 4. バックエンド・データベースの起動

Docker Desktopを起動した状態で、
リポジトリのルートディレクトリから実行してください。

```bash
docker compose config --quiet
docker compose up -d --build
docker compose exec backend python manage.py migrate
docker compose ps
```

APIの動作確認：

http://localhost:8000/api/health/

statusとdatabaseが両方okであれば接続成功です。

### 見本の投稿を入れる（開発用）

```bash
docker compose exec backend python manage.py seed_posts
```

投稿10件と、必要な仮ユーザー・カテゴリが自分のDBに入ります。
何度実行しても同じ投稿は増えず、元のデータも消えません。
10件のうち1件は削除済み（status が deleted）で、検索や一覧に出ないことの確認に使います。

## 5. フロントエンドの起動

別のターミナルを開き、以下を実行してください。

```bash
cd frontend
flutter pub get
flutter run -d chrome --web-port=3000 --dart-define=API_BASE_URL=http://localhost:8000
```

Edgeを使用する場合は -d chrome を
-d edge に変更してください。

画面上の「接続確認」ボタンを押してください。
API: ok / DB: ok と表示されれば成功です。

## 6. 動作確認・テスト

フロントエンド：

```bash
cd frontend
dart format lib test
flutter analyze
flutter test
```

バックエンド（リポジトリ直下）：

```bash
docker compose exec backend python manage.py check
docker compose exec backend python -m pip check
```

## 7. 開発環境の停止

Flutterの実行中に q を入力してください。

リポジトリ直下で以下を実行してください。

```bash
docker compose down
```

docker compose down -v はDBのデータを削除するため、
通常の停止操作では使用しないでください。

## 8. GitHubの運用ルール

mainブランチに直接pushしないでください。

作業開始時：

```bash
git switch main
git pull --ff-only
git switch -c 自分の名前/作業内容
```

作業終了時：

```bash
git status
git add 変更したファイル
git commit -m "変更内容"
git push -u origin 自分の名前/作業内容
```

GitHub上でPull Requestを作成し、
メンバー1人以上の承認を得てからマージしてください。

## 9. 注意事項

- .env、APIキー、パスワードはコミットしない
- 各自のローカルDBで開発する
- Flutterのバージョンを無断で更新しない
- API・DBの仕様変更は担当者間で共有する
- 独自のユーザーモデルとDB設計の確定後に正式なマイグレーションを行う
- 疎通確認画面とHealth APIは開発環境確認用
- AI_MODE=mockは将来のモック実装に向けた設定であり、現時点ではAI機能は未実装
- 現在のDocker構成はローカル開発専用であり、本番公開には使用しない

## 10. トラブル時の確認

```bash
flutter doctor -v
flutter --version
docker compose ps
docker compose logs --tail=80 backend
docker compose logs --tail=80 db
```

エラーが発生した場合は、
実行したコマンドとエラーメッセージをチーム内で共有してください。
秘密情報は共有しないでください。
