import SwiftUI
import AppKit
import ChoiokiCore

/// Finder へのドラッグを常にコピーに固定し、Delete キーで選択削除を通知する NSCollectionView。
///
/// ファイル URL を直接渡すと、同一ボリュームでは Finder が move を選び、シェルフの一時ファイルを
/// 移動（＝削除）してしまう。source operation mask を .copy に固定し、常にコピー・元はシェルフに
/// 残す（CLAUDE.md 3.2）を保証する。
final class CopyingCollectionView: NSCollectionView {
    /// Delete / Forward-Delete 押下時に、選択中の indexPath を通知する。
    var onDeleteKey: ((Set<IndexPath>) -> Void)?

    override func draggingSession(_ session: NSDraggingSession,
                                  sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        .copy
    }

    override func keyDown(with event: NSEvent) {
        // 51 = Delete(Backspace), 117 = Forward Delete
        if (event.keyCode == 51 || event.keyCode == 117), !selectionIndexPaths.isEmpty {
            onDeleteKey?(selectionIndexPaths)
            return
        }
        super.keyDown(with: event)
    }
}

/// シェルフのアイテム一覧。複数選択＋複数同時ドラッグアウト＋選択削除のため NSCollectionView を用いる。
/// クリック/⌘/⇧ で複数選択し、選択タイルをまとめて Finder へドラッグ、または Delete で削除できる。
struct ItemCollectionView: NSViewRepresentable {
    let items: [ShelfItem]
    /// 選択削除されたアイテムの id を親へ通知する。
    let onDelete: ([UUID]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSScrollView {
        let collectionView = CopyingCollectionView()
        let layout = NSCollectionViewFlowLayout()
        layout.itemSize = NSSize(width: 84, height: 84)
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 12
        layout.sectionInset = NSEdgeInsets(top: 14, left: 14, bottom: 14, right: 14)
        collectionView.collectionViewLayout = layout
        collectionView.dataSource = context.coordinator
        collectionView.delegate = context.coordinator
        collectionView.isSelectable = true
        collectionView.allowsMultipleSelection = true
        collectionView.allowsEmptySelection = true
        collectionView.backgroundColors = [.clear]
        collectionView.register(ShelfCollectionItem.self,
                                forItemWithIdentifier: ShelfCollectionItem.identifier)
        // 他アプリ・自アプリのどちらへドラッグしてもコピー扱いにする。
        collectionView.setDraggingSourceOperationMask(.copy, forLocal: false)
        collectionView.setDraggingSourceOperationMask(.copy, forLocal: true)

        let scrollView = NSScrollView()
        scrollView.documentView = collectionView
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true

        let coordinator = context.coordinator
        coordinator.items = items
        coordinator.onDelete = onDelete
        collectionView.onDeleteKey = { [coordinator] indexPaths in
            coordinator.deleteSelected(indexPaths)
        }
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.items = items
        context.coordinator.onDelete = onDelete
        (scrollView.documentView as? NSCollectionView)?.reloadData()
    }

    @MainActor
    final class Coordinator: NSObject, NSCollectionViewDataSource, NSCollectionViewDelegate {
        var items: [ShelfItem] = []
        var onDelete: (([UUID]) -> Void)?

        /// 選択中の indexPath をアイテム id に変換して削除を通知する。
        func deleteSelected(_ indexPaths: Set<IndexPath>) {
            let ids = indexPaths.compactMap { indexPath -> UUID? in
                guard indexPath.item < items.count else { return nil }
                return items[indexPath.item].id
            }
            onDelete?(ids)
        }

        func collectionView(_ collectionView: NSCollectionView,
                            numberOfItemsInSection section: Int) -> Int {
            items.count
        }

        func collectionView(_ collectionView: NSCollectionView,
                            itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
            let item = collectionView.makeItem(withIdentifier: ShelfCollectionItem.identifier,
                                               for: indexPath) as! ShelfCollectionItem
            let shelfItem = items[indexPath.item]
            item.configure(with: shelfItem) { [weak self] in
                self?.onDelete?([shelfItem.id])
            }
            return item
        }

        // MARK: - ドラッグアウト

        func collectionView(_ collectionView: NSCollectionView,
                            canDragItemsAt indexPaths: Set<IndexPath>,
                            with event: NSEvent) -> Bool {
            true
        }

        /// 選択した各アイテムごとに呼ばれる。file/image はファイル URL、text/url は文字列を渡す。
        func collectionView(_ collectionView: NSCollectionView,
                            pasteboardWriterForItemAt indexPath: IndexPath) -> NSPasteboardWriting? {
            let shelfItem = items[indexPath.item]
            switch shelfItem.kind {
            case .file, .image:
                // 既にローカルにある一時ファイルなので、プロミスではなくファイル URL を直接渡す。
                guard let url = shelfItem.fileURL else { return nil }
                return url as NSURL
            case .text, .url:
                return (shelfItem.text ?? "") as NSString
            }
        }
    }
}
