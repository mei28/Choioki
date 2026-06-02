import Foundation

/// 1つのスタック（タブ）。タスクごとにアイテムを分けるための単位。
///
/// ファイルのコピー保持は内部の ItemStore が担う。表示ラベルは位置で決まるため
/// スタック自身は名前を持たず、id とアイテム一覧だけを公開する。
public final class ShelfStack: Identifiable {
    public let id: UUID

    /// このスタックのアイテム保存ストア（モジュール内部で利用）。
    let store: ItemStore

    /// このスタックのアイテム一覧（追加順）。
    public var items: [ShelfItem] { store.items }

    init(id: UUID = UUID(), store: ItemStore) {
        self.id = id
        self.store = store
    }
}
