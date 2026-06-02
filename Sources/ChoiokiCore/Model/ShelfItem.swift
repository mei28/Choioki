import Foundation

/// シェルフに置かれた1アイテム。
///
/// 最小実装。kind / text / thumbnail / createdAt 等の属性は
/// 後続のテストで必要になった時点で追加する（YAGNI）。
public struct ShelfItem: Identifiable {
    public let id: UUID

    /// コピー先の一時ファイル URL（file / image の場合）。
    public var fileURL: URL?

    public init(id: UUID, fileURL: URL? = nil) {
        self.id = id
        self.fileURL = fileURL
    }
}
