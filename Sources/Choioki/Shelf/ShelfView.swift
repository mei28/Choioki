import SwiftUI

/// シェルフ本体。ポップオーバー内に表示する。
///
/// Milestone A: 空状態のみ。ドロップ受付・タイル表示は次の段階で追加する。
struct ShelfView: View {
    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().opacity(0.5)
            emptyState
        }
        .frame(width: 300, height: 360)
        .background(.regularMaterial) // すりガラス（CLAUDE.md 6.2）
    }

    private var header: some View {
        HStack {
            Text("Choioki")
                .font(.subheadline.weight(.semibold))
            Spacer()
            // アイテム数バッジ・全消去ボタンはドロップイン実装後に追加する
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "tray.and.arrow.down")
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(.secondary)
            Text("ファイルをここにドロップ")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(20)
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                .foregroundStyle(.quaternary)
                .padding(12)
        )
    }
}
