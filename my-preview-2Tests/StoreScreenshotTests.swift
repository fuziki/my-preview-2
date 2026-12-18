#if targetEnvironment(simulator)
import SwiftUI
import Testing
import UIKit

/// App Store 風のスクリーンショットを撮って readme-assets/screenshots/ へ保存する。
/// 通常のテスト実行では使わず、`make screenshots`（Scripts/capture-screenshots.sh）から単独で実行する。
@MainActor
@Suite(.serialized) // ウィンドウを使うので1枚ずつ撮る
struct StoreScreenshotTests {

    @Test(arguments: ScreenshotSlide.allCases)
    func capture(slide: ScreenshotSlide) async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let factory = ScreenshotScreenFactory(slide: slide)

        let host = UIHostingController(rootView: StoreScreenshotView(slide: slide) {
            factory.makeScreen(slide)
        })
        host.safeAreaRegions = []

        let window = UIWindow(windowScene: scene)
        window.windowLevel = .statusBar + 1
        window.rootViewController = host
        window.makeKeyAndVisible()
        defer { window.isHidden = true }

        try await Task.sleep(for: .seconds(2)) // 一覧・画像の読み込み待ち

        let format = UIGraphicsImageRendererFormat.preferred()
        format.opaque = true
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }

        // シミュレータからは Mac のファイルへ直接書けるので、リポジトリ直下の readme-assets へ保存する
        let repositoryRoot = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let directory = repositoryRoot.appending(path: "readme-assets/screenshots")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let data = try #require(image.pngData())
        try data.write(to: directory.appending(path: "iphone-\(slide.rawValue).png"))
    }
}
#endif
