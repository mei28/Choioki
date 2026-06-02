import SwiftUI
import AppKit
import ChoiokiCore

/// シェルフのアイテム一覧。複数選択＋複数同時ドラッグアウトのため NSCollectionView を用いる。
///
/// クリック/⌘/⇧ で複数選択し、選択タイルをまとめて Finder へドラッグできる。
/// 各アイテムはファイルプロミス（NSFilePromiseProvider）として渡し、ドロップ先確定時にコピーする。
/// Finder へのドラッグを常にコピー扱いに固定する NSCollectionView。
///
/// ファイル URL を直接渡すと、同一ボリュームでは Finder が move を選び、
/// シェルフの一時ファイルを移動（＝削除）してしまう。source operation mask を
/// .copy に固定して、常にコピー・元はシェルフに残す（CLAUDE.md 3.2）を保証する。
final class CopyingCollectionView: NSCollectionView {
    override func draggingSession(_ session: NSDraggingSession,
                                  sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
        .copy
    }
}

struct ItemCollectionView: NSViewRepresentable {
    let items: [ShelfItem]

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

        context.coordinator.items = items
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.items = items
        (scrollView.documentView as? NSCollectionView)?.reloadData()
    }

    @MainActor
    final class Coordinator: NSObject, NSCollectionViewDataSource, NSCollectionViewDelegate {
        var items: [ShelfItem] = []

        func collectionView(_ collectionView: NSCollectionView,
                            numberOfItemsInSection section: Int) -> Int {
            items.count
        }

        func collectionView(_ collectionView: NSCollectionView,
                            itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
            let item = collectionView.makeItem(withIdentifier: ShelfCollectionItem.identifier,
                                               for: indexPath) as! ShelfCollectionItem
            item.configure(with: items[indexPath.item])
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
