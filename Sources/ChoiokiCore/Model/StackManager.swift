import Foundation

/// 複数スタック（タブ）を保持し、アクティブなスタックを切り替える。
///
/// 各スタックは独自の ItemStore を持つ。ファイルのコピー先 `<item-uuid>/` は
/// アイテムごとに固有なので、全スタックで rootDirectory を共有しても衝突しない。
/// 永続化はしない（再起動でリセット）。
public final class StackManager {
    private let rootDirectory: URL

    public private(set) var stacks: [ShelfStack]
    public private(set) var activeStackID: UUID

    public init(rootDirectory: URL) {
        self.rootDirectory = rootDirectory
        let stack = ShelfStack(name: "1", store: ItemStore(rootDirectory: rootDirectory))
        self.stacks = [stack]
        self.activeStackID = stack.id
    }

    /// 現在アクティブなスタック。activeStackID は常に既存スタックを指す不変条件を持つ。
    public var activeStack: ShelfStack {
        stacks.first { $0.id == activeStackID }!
    }

    // MARK: - スタック操作

    /// 新しいスタックを追加し、それをアクティブにする。
    @discardableResult
    public func addStack(name: String) -> ShelfStack {
        let stack = ShelfStack(name: name, store: ItemStore(rootDirectory: rootDirectory))
        stacks.append(stack)
        activeStackID = stack.id
        return stack
    }

    /// 指定スタックをアクティブにする（存在しない id は無視）。
    public func selectStack(id: UUID) {
        guard stacks.contains(where: { $0.id == id }) else { return }
        activeStackID = id
    }

    /// 指定スタックとそのファイルを削除する。
    /// 最低1スタックは常に残し、削除対象がアクティブなら近いスタックをアクティブにする。
    public func removeStack(id: UUID) throws {
        guard let index = stacks.firstIndex(where: { $0.id == id }) else { return }
        try stacks[index].store.removeAll()
        stacks.remove(at: index)

        if stacks.isEmpty {
            let stack = ShelfStack(name: "1", store: ItemStore(rootDirectory: rootDirectory))
            stacks = [stack]
            activeStackID = stack.id
        } else if activeStackID == id {
            let newIndex = min(index, stacks.count - 1)
            activeStackID = stacks[newIndex].id
        }
    }

    // MARK: - アクティブスタックへの item 操作

    @discardableResult
    public func add(fileURL: URL) throws -> ShelfItem {
        try activeStack.store.add(fileURL: fileURL)
    }

    @discardableResult
    public func add(text: String) -> ShelfItem {
        activeStack.store.add(text: text)
    }

    @discardableResult
    public func add(url: URL) -> ShelfItem {
        activeStack.store.add(url: url)
    }

    public func removeItem(id: UUID) throws {
        try activeStack.store.remove(id: id)
    }

    public func removeAllItems() throws {
        try activeStack.store.removeAll()
    }
}
