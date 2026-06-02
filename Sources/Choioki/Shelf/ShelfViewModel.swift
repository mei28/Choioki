import Foundation
import Observation
import ChoiokiCore

/// シェルフの表示状態を SwiftUI に橋渡しする ViewModel。
///
/// 保存ロジック自体は ChoiokiCore.ItemStore が持つ。ここはその結果を
/// 監視可能な状態として公開し、ドロップ受付などの表示状態を足すだけ。
@Observable
@MainActor
final class ShelfViewModel {
    private let store: ItemStore

    /// 現在シェルフにあるアイテム（store のスナップショット）。
    private(set) var items: [ShelfItem]

    /// ドロップ受付中かどうか（枠のハイライト用）。
    var isTargeted = false

    init(store: ItemStore) {
        self.store = store
        self.items = store.items
    }

    func addFile(_ url: URL) throws {
        _ = try store.add(fileURL: url)
        refresh()
    }

    func addText(_ text: String) {
        store.add(text: text)
        refresh()
    }

    func addURL(_ url: URL) {
        store.add(url: url)
        refresh()
    }

    func remove(_ id: UUID) throws {
        try store.remove(id: id)
        refresh()
    }

    func removeAll() throws {
        try store.removeAll()
        refresh()
    }

    private func refresh() {
        items = store.items
    }
}
