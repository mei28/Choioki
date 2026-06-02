import Foundation
import ChoiokiCore

/// アプリ既定のシェルフ用 StackManager を組み立てる。
/// 保存先は ~/Library/Application Support/Choioki/shelf/（CLAUDE.md 3.1）。
enum ShelfStoreFactory {
    static func makeDefault() -> StackManager {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let root = base.appendingPathComponent("Choioki/shelf", isDirectory: true)
        return StackManager(rootDirectory: root)
    }
}
