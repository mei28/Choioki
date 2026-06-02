import AppKit
import QuickLookThumbnailing
import ChoiokiCore

/// シェルフアイテムのサムネイルを QuickLook で生成・キャッシュする。
///
/// ロジック層(ChoiokiCore)を UI 非依存に保つため、サムネイル生成は app 層に置く。
/// 生成・キャッシュ・返却をすべて main actor 上で扱い、NSImage の越境を避ける。
@MainActor
final class ThumbnailProvider {
    static let shared = ThumbnailProvider()

    private var cache: [UUID: NSImage] = [:]

    /// アイテムのサムネイルを返す。生成できない種別/ファイルは nil（呼び出し側がアイコンへフォールバック）。
    func thumbnail(for item: ShelfItem, size: CGSize, scale: CGFloat) async -> NSImage? {
        if let cached = cache[item.id] { return cached }
        guard item.kind == .file || item.kind == .image,
              let url = item.fileURL else {
            return nil
        }

        let request = QLThumbnailGenerator.Request(
            fileAt: url,
            size: size,
            scale: scale,
            representationTypes: .thumbnail
        )

        do {
            let representation = try await QLThumbnailGenerator.shared.generateBestRepresentation(for: request)
            let image = representation.nsImage
            cache[item.id] = image
            return image
        } catch {
            // サムネイル非対応の種別では generateBestRepresentation は throw する。
            // これはエラーではなく「サムネイル無し」の正常系なので nil を返す。
            return nil
        }
    }
}
