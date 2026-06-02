import Testing
import Foundation
@testable import ChoiokiCore

@Suite struct ShelfItemTests {
    @Test("file の displayName はファイル名")
    func fileDisplayNameIsLastPathComponent() {
        let item = ShelfItem(id: UUID(), kind: .file,
                             fileURL: URL(fileURLWithPath: "/tmp/abc/report.pdf"))
        #expect(item.displayName == "report.pdf")
    }

    @Test("url の displayName はホスト")
    func urlDisplayNameIsHost() {
        let item = ShelfItem(id: UUID(), kind: .url, text: "https://example.com/page?q=1")
        #expect(item.displayName == "example.com")
    }

    @Test("text の displayName は先頭行")
    func textDisplayNameIsFirstLine() {
        let item = ShelfItem(id: UUID(), kind: .text, text: "1行目\n2行目")
        #expect(item.displayName == "1行目")
    }
}
