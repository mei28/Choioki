import SwiftUI
import AppKit
import ChoiokiCore

/// シェルフの個々のアイテムタイル。
///
/// サムネイル(QuickLook)が生成できれば中身プレビューを表示し、
/// 生成できない種別は種別アイコンへフォールバックする。
struct ShelfItemView: View {
    let item: ShelfItem
    /// 個別削除（ホバー時の×ボタン）。NSCollectionView 側の削除パスに繋ぐ。
    var onDelete: (() -> Void)?

    @State private var thumbnail: NSImage?
    @State private var isHovering = false

    var body: some View {
        VStack(spacing: 6) {
            preview
                .frame(width: 48, height: 44)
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
        .overlay(alignment: .topTrailing) {
            if isHovering, let onDelete {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, .secondary)
                }
                .buttonStyle(.plain)
                .help("Delete")
                .padding(2)
            }
        }
        .onHover { isHovering = $0 }
        // ドラッグアウトは NSCollectionView 側（複数同時対応）が担当する。
        .task(id: item.id) {
            // セル再利用で前のアイテムのサムネが残らないよう一旦クリアしてから読み込む。
            thumbnail = nil
            thumbnail = await ThumbnailProvider.shared.thumbnail(
                for: item,
                size: CGSize(width: 64, height: 64),
                scale: 2
            )
        }
    }

    @ViewBuilder
    private var preview: some View {
        if let thumbnail {
            Image(nsImage: thumbnail)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        } else {
            Image(systemName: symbolName)
                .font(.system(size: 26, weight: .light))
                .foregroundStyle(.secondary)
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
