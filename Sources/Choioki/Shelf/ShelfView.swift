import SwiftUI
import ChoiokiCore

/// シェルフ本体。ポップオーバー内に表示する。
///
/// ドロップ受付・タイル表示・複数選択ドラッグアウト・削除（選択 Delete / 全消去）。
struct ShelfView: View {
    let viewModel: ShelfViewModel

    @State private var showClearConfirmation = false

    var body: some View {
        VStack(spacing: 0) {
            header
            tabBar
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
            Spacer()
            if !viewModel.items.isEmpty {
                Button {
                    showClearConfirmation = true
                } label: {
                    Image(systemName: "trash")
                }
                .buttonStyle(.borderless)
                .help("全消去")
                .confirmationDialog("このスタックを空にしますか？", isPresented: $showClearConfirmation) {
                    Button("全消去", role: .destructive) { clearAll() }
                    Button("キャンセル", role: .cancel) {}
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    // MARK: - タブ（スタック切替）

    private var tabBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.stacks) { tab in
                    tabChip(tab)
                }
                addTabButton
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 8)
        }
    }

    /// タブ。本体は位置番号（左から 1..N）。件数は角の小バッジで番号と区別する。
    private func tabChip(_ tab: StackTab) -> some View {
        let isActive = tab.id == viewModel.activeStackID
        return Button {
            viewModel.selectStack(tab.id)
        } label: {
            Text(tab.name)
                .font(.caption.weight(isActive ? .semibold : .regular))
                .padding(.horizontal, 11)
                .padding(.vertical, 4)
                .background(
                    Capsule().fill(isActive ? Color.accentColor.opacity(0.25)
                                            : Color.secondary.opacity(0.12))
                )
                .overlay(alignment: .topTrailing) {
                    if tab.count > 0 {
                        Text("\(tab.count)")
                            .font(.system(size: 9, weight: .bold))
                            .monospacedDigit()
                            .foregroundStyle(.white)
                            .padding(.horizontal, 3)
                            .frame(minWidth: 15, minHeight: 15)
                            .background(Capsule().fill(Color.secondary))
                            .offset(x: 7, y: -6)
                    }
                }
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("このスタックを削除", role: .destructive) {
                deleteStack(tab.id)
            }
        }
    }

    private var addTabButton: some View {
        Button {
            viewModel.addStack()
        } label: {
            Image(systemName: "plus")
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color.secondary.opacity(0.12)))
        }
        .buttonStyle(.plain)
        .help("新しいスタック")
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.items.isEmpty {
            emptyState
        } else {
            // 複数選択＋複数同時ドラッグアウト＋選択削除のため AppKit の NSCollectionView を使う。
            ItemCollectionView(items: viewModel.items, onDelete: deleteItems)
        }
    }

    // MARK: - 削除

    /// 選択削除されたアイテムを順に削除する。
    private func deleteItems(_ ids: [UUID]) {
        for id in ids {
            do {
                try viewModel.remove(id)
            } catch {
                NSLog("Choioki: failed to remove item: \(error)")
            }
        }
    }

    /// アクティブスタックを全消去。
    private func clearAll() {
        do {
            try viewModel.removeAll()
        } catch {
            NSLog("Choioki: failed to clear shelf: \(error)")
        }
    }

    /// スタックを削除（最低1スタックは Core が維持）。
    private func deleteStack(_ id: UUID) {
        do {
            try viewModel.removeStack(id)
        } catch {
            NSLog("Choioki: failed to remove stack: \(error)")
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
