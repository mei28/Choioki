import Testing
import Foundation
@testable import ChoiokiCore

@Suite struct StackManagerTests {
    private func makeTempRoot() throws -> URL {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("ChoiokiStackTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        return root
    }

    @Test("初期化すると既定スタックが1つあり、アクティブで空")
    func startsWithOneActiveEmptyStack() throws {
        let manager = StackManager(rootDirectory: try makeTempRoot())

        #expect(manager.stacks.count == 1)
        #expect(manager.activeStackID == manager.stacks[0].id)
        #expect(manager.activeStack.items.isEmpty)
    }

    @Test("addStack で新しいスタックが追加されアクティブになる")
    func addStackBecomesActive() throws {
        let manager = StackManager(rootDirectory: try makeTempRoot())
        let first = manager.activeStackID

        let second = manager.addStack(name: "2")

        #expect(manager.stacks.count == 2)
        #expect(manager.activeStackID == second.id)
        #expect(manager.activeStackID != first)
    }

    @Test("スタックごとに items は独立し、selectStack で切り替わる")
    func itemsAreIsolatedAndSelectable() throws {
        let manager = StackManager(rootDirectory: try makeTempRoot())
        let first = manager.activeStackID
        manager.add(text: "A-1") // first スタックへ

        let second = manager.addStack(name: "2") // アクティブ化
        manager.add(text: "B-1") // second スタックへ

        #expect(manager.activeStack.id == second.id)
        #expect(manager.activeStack.items.map(\.text) == ["B-1"])

        manager.selectStack(id: first)
        #expect(manager.activeStackID == first)
        #expect(manager.activeStack.items.map(\.text) == ["A-1"])
    }

    @Test("非アクティブなスタックを removeStack してもアクティブは保たれる")
    func removeNonActiveStackKeepsActive() throws {
        let manager = StackManager(rootDirectory: try makeTempRoot())
        let first = manager.activeStackID
        let second = manager.addStack(name: "2")
        manager.selectStack(id: first)

        try manager.removeStack(id: second.id)

        #expect(manager.stacks.count == 1)
        #expect(manager.activeStackID == first)
    }

    @Test("アクティブなスタックを removeStack すると別スタックがアクティブになる")
    func removeActiveStackMovesActive() throws {
        let manager = StackManager(rootDirectory: try makeTempRoot())
        let first = manager.activeStackID
        let second = manager.addStack(name: "2") // active = second

        try manager.removeStack(id: second.id)

        #expect(manager.stacks.count == 1)
        #expect(manager.activeStackID == first)
    }

    @Test("最後のスタックを removeStack すると空の新スタックが作られる（0にならない）")
    func removingLastStackKeepsOne() throws {
        let manager = StackManager(rootDirectory: try makeTempRoot())
        let only = manager.activeStackID

        try manager.removeStack(id: only)

        #expect(manager.stacks.count == 1)
        #expect(manager.activeStackID == manager.stacks[0].id)
        #expect(manager.activeStackID != only)
        #expect(manager.activeStack.items.isEmpty)
    }
}
