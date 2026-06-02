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

# 配布用 .app バンドルを作成（自己署名 / ad-hoc）
bundle:
    swift build -c release
    rm -rf dist/Choioki.app
    mkdir -p dist/Choioki.app/Contents/MacOS
    mkdir -p dist/Choioki.app/Contents/Resources
    cp .build/release/Choioki dist/Choioki.app/Contents/MacOS/Choioki
    cp Packaging/Info.plist dist/Choioki.app/Contents/Info.plist
    mkdir -p dist/Choioki.app/Contents/Resources/en.lproj dist/Choioki.app/Contents/Resources/ja.lproj
    cp Packaging/en.lproj/Localizable.strings dist/Choioki.app/Contents/Resources/en.lproj/
    cp Packaging/ja.lproj/Localizable.strings dist/Choioki.app/Contents/Resources/ja.lproj/
    codesign --force --sign - dist/Choioki.app
    @echo "dist/Choioki.app を作成しました（open dist/Choioki.app で起動）"

# 配布用 .dmg を作成（Applications へのドラッグ用エイリアス付き）
dist: bundle
    rm -rf dist/dmg dist/Choioki.dmg
    mkdir -p dist/dmg
    cp -R dist/Choioki.app dist/dmg/
    ln -s /Applications dist/dmg/Applications
    hdiutil create -volname Choioki -srcfolder dist/dmg -ov -format UDZO dist/Choioki.dmg
    rm -rf dist/dmg
    @echo "dist/Choioki.dmg を作成しました"
