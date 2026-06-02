// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Choioki",
    platforms: [
        .macOS(.v26)
    ],
    targets: [
        // テスト可能なロジック層（モデル・ストア・ドロップ解析）。UI に依存しない。
        .target(
            name: "ChoiokiCore"
        ),
        // メニューバー常駐アプリ本体（AppKit + SwiftUI）。ChoiokiCore に依存する。
        .executableTarget(
            name: "Choioki",
            dependencies: ["ChoiokiCore"]
        ),
        // ChoiokiCore のユニットテスト（swift test で実行）。
        .testTarget(
            name: "ChoiokiCoreTests",
            dependencies: ["ChoiokiCore"]
        ),
    ]
)
