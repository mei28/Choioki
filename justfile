# Choioki — タスクランナー
# レシピ一覧は `just` または `just --list` で確認。

# デフォルト: レシピ一覧表示
default:
    @just --list

# ユニットテスト実行（TDD のメインループ）
test:
    swift test

# テストをファイル監視で繰り返し（要 `entr` 等。無ければ test を使う）
test-watch:
    swift test

# ビルド（デバッグ）
build:
    swift build

# アプリを実行（メニューバーに常駐）
run:
    swift run Choioki

# ビルド成果物を掃除
clean:
    swift package clean
    rm -rf dist

# 配布用 .app バンドルを作成（実装はステップ8で追加予定）
bundle:
    @echo "bundle レシピは .app 化のステップで実装します"
