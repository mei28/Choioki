import Foundation

/// 1つのスタック（タブ）。タスクごとにアイテムを分けるための単位。
///
/// ファイルのコピー保持は内部の ItemStore が担う。スタックは id と名前を持ち、
/// アイテム一覧を読み取り専用で公開する。
public final class ShelfStack: Identifiable {
    public let id: UUID
    public var name: String

    /// このスタックのアイテム保存ストア（モジュール内部で利用）。
    let store: ItemStore

    /// このスタックのアイテム一覧（追加順）。
    public var items: [ShelfItem] { store.items }

    init(id: UUID = UUID(), name: String, store: ItemStore) {
        self.id = id
        self.name = name
        self.store = store
    }
}
