import SwiftUI
import ChoiokiCore

/// シェルフ本体。ポップオーバー内に表示する。
///
/// Milestone B: ファイルのドロップ受付・タイル表示・受付ハイライト。
/// 削除ボタン・ドラッグアウト・サムネイルは後続の段階で追加する。
struct ShelfView: View {
    let viewModel: ShelfViewModel

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().opacity(0.5)
            content
        }
        .frame(width: 300, height: 360)
        .background(.regularMaterial) // すりガラス（CLAUDE.md 6.2）
        .dropDestination(for: URL.self) { urls, _ in
            handleDrop(urls)
        } isTargeted: { targeted in
            viewModel.isTargeted = targeted
        }
        .overlay {
            // ドロップ受付中はアクセントカラーで枠を発光（CLAUDE.md 6.4）
            if viewModel.isTargeted {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.accentColor, lineWidth: 2)
                    .padding(1)
            }
        }
        .animation(.spring(duration: 0.25), value: viewModel.isTargeted)
        .animation(.spring(duration: 0.25), value: viewModel.items.count)
    }

    // MARK: - ドロップ処理

    /// ファイル URL のみ受け取り、ストアへコピーする。
    /// 失敗は握りつぶさず NSLog に明示する（fail fast の方針に沿う）。
    private func handleDrop(_ urls: [URL]) -> Bool {
        var added = false
        for url in urls where url.isFileURL {
            do {
                try viewModel.addFile(url)
                added = true
            } catch {
                NSLog("Choioki: failed to add \(url.lastPathComponent): \(error)")
            }
        }
        return added
    }

    // MARK: - サブビュー

    private var header: some View {
        HStack(spacing: 6) {
            Text("Choioki")
                .font(.subheadline.weight(.semibold))
            if !viewModel.items.isEmpty {
                Text("\(viewModel.items.count)")
                    .font(.caption2.weight(.semibold))
                    .monospacedDigit()
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(.quaternary))
            }
            Spacer()
            // 全消去ボタンは削除フェーズで追加する
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.items.isEmpty {
            emptyState
        } else {
            itemGrid
        }
    }

    private var itemGrid: some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 80), spacing: 10)],
                spacing: 10
            ) {
                ForEach(viewModel.items) { item in
                    ShelfItemView(item: item)
                }
            }
            .padding(12)
        }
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
