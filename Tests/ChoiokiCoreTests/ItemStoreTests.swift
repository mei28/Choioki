import Testing
import Foundation
@testable import ChoiokiCore

@Suite struct ItemStoreTests {
    /// テスト用に独立した store ルートディレクトリを作る。
    private func makeTempRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ChoiokiTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    /// 既知の内容を持つソースファイルを一時ディレクトリに作る。
    private func makeSourceFile(name: String, contents: String) throws -> URL {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("ChoiokiSrc-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let file = dir.appendingPathComponent(name)
        try Data(contents.utf8).write(to: file)
        return file
    }

    @Test("add(fileURL:) はファイルを store ルート配下にコピーする（非破壊）")
    func addCopiesFileIntoStore() throws {
        let root = try makeTempRoot()
        let store = ItemStore(rootDirectory: root)
        let source = try makeSourceFile(name: "hello.txt", contents: "ちょい置き")

        let item = try store.add(fileURL: source)

        // コピー先が存在し、store ルート配下にある
        let copied = try #require(item.fileURL)
        #expect(FileManager.default.fileExists(atPath: copied.path))
        #expect(copied.path.hasPrefix(root.path))

        // 非破壊: 元ファイルは残っている
        #expect(FileManager.default.fileExists(atPath: source.path))

        // 中身が元と一致する
        let copiedContents = try String(contentsOf: copied, encoding: .utf8)
        #expect(copiedContents == "ちょい置き")
    }

    @Test("add したアイテムは items に追加順で列挙される")
    func addedItemsAreListed() throws {
        let store = ItemStore(rootDirectory: try makeTempRoot())
        #expect(store.items.isEmpty)

        let first = try store.add(fileURL: try makeSourceFile(name: "a.txt", contents: "a"))
        let second = try store.add(fileURL: try makeSourceFile(name: "b.txt", contents: "b"))

        #expect(store.items.map(\.id) == [first.id, second.id])
    }

    @Test("remove(id:) はアイテムと実ファイルを削除する")
    func removeDeletesItemAndFile() throws {
        let store = ItemStore(rootDirectory: try makeTempRoot())
        let keep = try store.add(fileURL: try makeSourceFile(name: "keep.txt", contents: "keep"))
        let drop = try store.add(fileURL: try makeSourceFile(name: "drop.txt", contents: "drop"))
        let dropFile = try #require(drop.fileURL)

        try store.remove(id: drop.id)

        // items から消え、もう一方は残る
        #expect(store.items.map(\.id) == [keep.id])
        // 実ファイルも消えている
        #expect(!FileManager.default.fileExists(atPath: dropFile.path))
    }

    @Test("removeAll() は全アイテムと実ファイルを削除する")
    func removeAllClearsEverything() throws {
        let store = ItemStore(rootDirectory: try makeTempRoot())
        let a = try store.add(fileURL: try makeSourceFile(name: "a.txt", contents: "a"))
        _ = try store.add(fileURL: try makeSourceFile(name: "b.txt", contents: "b"))
        let aFile = try #require(a.fileURL)

        try store.removeAll()

        #expect(store.items.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: aFile.path))
    }

    @Test("画像ファイルを add すると kind は .image")
    func addImageFileSetsImageKind() throws {
        let store = ItemStore(rootDirectory: try makeTempRoot())
        let item = try store.add(fileURL: try makeSourceFile(name: "pic.png", contents: "x"))
        #expect(item.kind == .image)
    }

    @Test("画像以外のファイルを add すると kind は .file")
    func addNonImageFileSetsFileKind() throws {
        let store = ItemStore(rootDirectory: try makeTempRoot())
        let item = try store.add(fileURL: try makeSourceFile(name: "doc.txt", contents: "x"))
        #expect(item.kind == .file)
    }

    @Test("add(text:) は kind .text のアイテムを作り、ファイル化しない")
    func addTextStoresMetadataOnly() throws {
        let store = ItemStore(rootDirectory: try makeTempRoot())
        let item = store.add(text: "メモ")
        #expect(item.kind == .text)
        #expect(item.text == "メモ")
        #expect(item.fileURL == nil)
        #expect(store.items.map(\.id) == [item.id])
    }

    @Test("add(url:) は kind .url のアイテムを作り、文字列として保持する")
    func addURLStoresAbsoluteString() throws {
        let store = ItemStore(rootDirectory: try makeTempRoot())
        let item = store.add(url: URL(string: "https://example.com/page")!)
        #expect(item.kind == .url)
        #expect(item.text == "https://example.com/page")
        #expect(item.fileURL == nil)
    }
}
