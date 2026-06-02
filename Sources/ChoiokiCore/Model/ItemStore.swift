import Foundation

/// シェルフのアイテムを一時フォルダへ「コピー方式」で保持するストア。
///
/// 設計判断(CLAUDE.md 3.1): 元ファイルを参照せずコピーして保持する。
/// 集めている最中に元を移動・リネーム・削除しても壊れないことを優先する。
public final class ItemStore {
    /// シェルフの保存ルート。各アイテムはこの配下の `<uuid>/` に入る。
    private let rootDirectory: URL

    /// 現在シェルフにあるアイテム。追加順（古い→新しい）。
    public private(set) var items: [ShelfItem] = []

    public init(rootDirectory: URL) {
        self.rootDirectory = rootDirectory
    }

    /// ファイルを store ルート配下の固有ディレクトリへコピーし、アイテムを返す。
    /// エラーは握りつぶさず呼び出し元へ伝播する（fail fast）。
    public func add(fileURL: URL) throws -> ShelfItem {
        let id = UUID()
        let itemDirectory = rootDirectory.appendingPathComponent(id.uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: itemDirectory, withIntermediateDirectories: true)

        let destination = itemDirectory.appendingPathComponent(fileURL.lastPathComponent)
        try FileManager.default.copyItem(at: fileURL, to: destination)

        let item = ShelfItem(id: id, kind: .forFile(destination), fileURL: destination)
        items.append(item)
        return item
    }

    /// テキストをメタデータとして追加する（ファイル化しない）。
    @discardableResult
    public func add(text: String) -> ShelfItem {
        let item = ShelfItem(id: UUID(), kind: .text, text: text)
        items.append(item)
        return item
    }

    /// URL をメタデータ（絶対文字列）として追加する（ファイル化しない）。
    @discardableResult
    public func add(url: URL) -> ShelfItem {
        let item = ShelfItem(id: UUID(), kind: .url, text: url.absoluteString)
        items.append(item)
        return item
    }

    /// 指定 ID のアイテムを items から外し、その固有ディレクトリごと削除する。
    public func remove(id: UUID) throws {
        let itemDirectory = rootDirectory.appendingPathComponent(id.uuidString, isDirectory: true)
        try FileManager.default.removeItem(at: itemDirectory)
        items.removeAll { $0.id == id }
    }

    /// 全アイテムを削除する（個別 remove と同じ後始末を全件に適用）。
    public func removeAll() throws {
        for item in items {
            let itemDirectory = rootDirectory.appendingPathComponent(item.id.uuidString, isDirectory: true)
            try FileManager.default.removeItem(at: itemDirectory)
        }
        items.removeAll()
    }
}
