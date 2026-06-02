import SwiftUI
import ChoiokiCore

/// シェルフの個々のアイテムタイル。
///
/// Milestone B: 種別アイコン + 表示名のみ。
/// サムネイル(QuickLook)・削除ボタンは後続の段階で追加する。
struct ShelfItemView: View {
    let item: ShelfItem

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: symbolName)
                .font(.system(size: 26, weight: .light))
                .frame(height: 38)
                .foregroundStyle(.secondary)
            Text(item.displayName)
                .font(.caption)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .frame(maxWidth: .infinity)
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(.background.opacity(0.5))
        )
        .onDrag { makeItemProvider() }
    }

    /// ドラッグアウト時に渡す内容。file/image はファイル本体、text/url は文字列。
    /// 出力先へはコピーされ、シェルフ側のアイテムは削除しない（MVP は常にコピー）。
    private func makeItemProvider() -> NSItemProvider {
        switch item.kind {
        case .file, .image:
            // file/image は store により必ず fileURL を持つ（不変条件）。
            guard let fileURL = item.fileURL,
                  let provider = NSItemProvider(contentsOf: fileURL) else {
                return NSItemProvider()
            }
            return provider
        case .text, .url:
            return NSItemProvider(object: (item.text ?? "") as NSString)
        }
    }

    private var symbolName: String {
        switch item.kind {
        case .file: return "doc"
        case .image: return "photo"
        case .text: return "text.alignleft"
        case .url: return "link"
        }
    }
}
