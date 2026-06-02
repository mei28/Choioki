import Foundation
import Observation
import ChoiokiCore

/// タブ表示用のスタック情報（id / 名前 / 件数）。
struct StackTab: Identifiable {
    let id: UUID
    let name: String
    let count: Int
}

/// シェルフの表示状態を SwiftUI に橋渡しする ViewModel。
///
/// 保存・スタック管理は ChoiokiCore.StackManager が持つ。ここはアクティブスタックの
/// 内容とタブ一覧を監視可能な状態として公開し、ドロップ受付などの表示状態を足す。
@Observable
@MainActor
final class ShelfViewModel {
    private let manager: StackManager

    /// アクティブスタックのアイテム（追加順）。
    private(set) var items: [ShelfItem]

    /// タブ一覧。
    private(set) var stacks: [StackTab]

    /// アクティブなスタックの id。
    private(set) var activeStackID: UUID

    /// ドロップ受付中かどうか（枠のハイライト用）。
    var isTargeted = false

    init(manager: StackManager) {
        self.manager = manager
        self.items = manager.activeStack.items
        self.activeStackID = manager.activeStackID
        self.stacks = Self.tabs(from: manager)
    }

    // MARK: - アイテム操作（アクティブスタックに作用）

    func addFile(_ url: URL) throws {
        _ = try manager.add(fileURL: url)
        refresh()
    }

    func addText(_ text: String) {
        manager.add(text: text)
        refresh()
    }

    func addURL(_ url: URL) {
        manager.add(url: url)
        refresh()
    }

    func remove(_ id: UUID) throws {
        try manager.removeItem(id: id)
        refresh()
    }

    func removeAll() throws {
        try manager.removeAllItems()
        refresh()
    }

    // MARK: - スタック操作

    func addStack() {
        manager.addStack()
        refresh()
    }

    func selectStack(_ id: UUID) {
        manager.selectStack(id: id)
        refresh()
    }

    func removeStack(_ id: UUID) throws {
        try manager.removeStack(id: id)
        refresh()
    }

    // MARK: - 同期

    private func refresh() {
        items = manager.activeStack.items
        activeStackID = manager.activeStackID
        stacks = Self.tabs(from: manager)
    }

    /// タブのラベルは位置で決める（左から 1..N）。削除すると自動で詰めて振り直される。
    private static func tabs(from manager: StackManager) -> [StackTab] {
        manager.stacks.enumerated().map { index, stack in
            StackTab(id: stack.id, name: String(index + 1), count: stack.items.count)
        }
    }
}
