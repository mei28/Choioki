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
}
