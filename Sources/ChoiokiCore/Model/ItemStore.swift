import Foundation

/// シェルフのアイテムを一時フォルダへ「コピー方式」で保持するストア。
///
/// 設計判断(CLAUDE.md 3.1): 元ファイルを参照せずコピーして保持する。
/// 集めている最中に元を移動・リネーム・削除しても壊れないことを優先する。
public final class ItemStore {
    /// シェルフの保存ルート。各アイテムはこの配下の `<uuid>/` に入る。
    private let rootDirectory: URL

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

        return ShelfItem(id: id, fileURL: destination)
    }
}
