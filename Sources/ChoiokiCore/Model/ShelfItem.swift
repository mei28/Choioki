import Foundation
import UniformTypeIdentifiers

/// シェルフアイテムの種別。
public enum ShelfItemKind: Equatable {
    case file
    case image
    case text
    case url

    /// ファイルの拡張子(UTType)から種別を判定する。
    /// 画像 UTType に適合すれば .image、それ以外は汎用の .file。
    static func forFile(_ fileURL: URL) -> ShelfItemKind {
        guard let type = UTType(filenameExtension: fileURL.pathExtension) else {
            return .file
        }
        return type.conforms(to: .image) ? .image : .file
    }
}

/// シェルフに置かれた1アイテム。
///
/// 最小実装。text / thumbnail / createdAt 等の属性は
/// 後続のテストで必要になった時点で追加する（YAGNI）。
public struct ShelfItem: Identifiable {
    public let id: UUID

    /// アイテムの種別（file / image / text / url）。
    public var kind: ShelfItemKind

    /// コピー先の一時ファイル URL（file / image の場合）。
    public var fileURL: URL?

    /// text / url の中身（これらはファイル化せずメタデータとして保持する）。
    public var text: String?

    public init(id: UUID, kind: ShelfItemKind, fileURL: URL? = nil, text: String? = nil) {
        self.id = id
        self.kind = kind
        self.fileURL = fileURL
        self.text = text
    }

    /// 一覧タイルに表示する短いラベル。種別ごとに導出する。
    /// file/image はファイル名、url はホスト、text は先頭行。
    public var displayName: String {
        switch kind {
        case .file, .image:
            return fileURL?.lastPathComponent ?? ""
        case .url:
            let raw = text ?? ""
            return URL(string: raw)?.host ?? raw
        case .text:
            return (text ?? "").split(separator: "\n", maxSplits: 1).first.map(String.init) ?? ""
        }
    }
}
