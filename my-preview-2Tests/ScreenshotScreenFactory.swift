#if targetEnvironment(simulator)
@testable import AppMain
import Core
import Foundation
import Mocks
import SwiftData
import UIKit
import UniformTypeIdentifiers

/// スクリーンショット用の画面を組み立てる。
/// 実アプリの AppState は永続化済みのレーティング等を拾って結果が毎回変わるため使わず、
/// インメモリのストアと専用の UserDefaults を注入した AppScreenProvider を自前で作る。
@MainActor
final class ScreenshotScreenFactory {

    private let provider: AppScreenProvider
    private let photoCollectionStore = PhotoCollectionStore()

    /// フィルター画面のシーンで選択済みにする条件
    private static let filterRating = RatingFilter(stars: 4, comparison: .atLeast)
    private static let filterColorLabels: Set<PhotoColorLabel> = [.red, .pink]

    /// 一覧に並べるモック写真のURL（MockFileSystemService が返す24枚と同じ並び）
    private static let photoURLs = (1...24).map { URL(fileURLWithPath: "/mock/mock-\($0).jpg") }

    /// - Parameter slide: 撮影するシーン。フィルター画面のシーンでは、一覧にも同じフィルターを反映した設定で起動する。
    init(slide: ScreenshotSlide) {
        let ratingStore = PhotoRatingStore(modelContainer: Self.makeInMemoryContainer(PhotoRatingRecord.self))
        let colorLabelStore = ColorLabelStore(modelContainer: Self.makeInMemoryContainer(ColorLabelRecord.self))
        Self.seed(ratingStore: ratingStore, colorLabelStore: colorLabelStore)

        let suiteName = "StoreScreenshot"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)

        // 設定はKeyPath経由の書き込みではなく初期値として渡す
        // （テスト側のKeyPathは本体のstorageKeysと一致せず、別キーに保存されてしまうため）
        var settings = UserDefaultsSettings.default()
        if slide == .filter {
            settings.ratingFilter = Self.filterRating
            settings.colorLabelFilter = Self.filterColorLabels
        }

        provider = AppScreenProvider(
            fileSystemService: MockFileSystemService(),
            imageLoaderService: MockImageLoaderService(),
            exifService: MockExifService(),
            thumbnailService: MockThumbnailService(),
            savedDateStore: SavedDateStore(modelContainer: Self.makeInMemoryContainer(SavedDateRecord.self)),
            ratingStore: ratingStore,
            colorLabelStore: colorLabelStore,
            keywordPeriodStore: KeywordPeriodStore(modelContainer: Self.makeInMemoryContainer(KeywordPeriodRecord.self)),
            settingsStore: UserDefaultsSettingsStore(defaultValue: settings, defaults: defaults),
            photoCollectionStore: photoCollectionStore,
            appIconService: AppIconService()
        )
    }

    /// シーンに対応する画面を返す。一覧は読み込み完了まで時間がかかるため、呼び出し側で待つ。
    func makeScreen(_ slide: ScreenshotSlide) -> UIViewController {
        switch slide {
        case .list:
            return makeFileBrowser()

        case .filter:
            let sheet = provider.makeViewController(.fileBrowserFilter(
                ratingFilter: Self.filterRating,
                colorLabelFilter: Self.filterColorLabels,
                savedFilter: nil,
                captureDateFilter: nil,
                onChange: { _, _, _, _ in }
            ))
            return ScreenshotSheetContainerViewController(background: makeFileBrowser(), sheet: sheet)

        case .rating:
            return makePhotoViewer(number: 3)

        case .exif:
            return makePhotoViewer(number: 8)
        }
    }

    // MARK: - private

    private func makeFileBrowser() -> UIViewController {
        let viewController = provider.makeViewController(.fileBrowser)
        // フォルダ選択をピッカーのデリゲート経由で再現し、モックの一覧を読み込ませる
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder])
        (viewController as? UIDocumentPickerDelegate)?
            .documentPicker?(picker, didPickDocumentsAt: [URL(fileURLWithPath: "/mock")])
        return UINavigationController(rootViewController: viewController)
    }

    private func makePhotoViewer(number: Int) -> UIViewController {
        photoCollectionStore.setURLs(Self.photoURLs)
        let input = PhotoViewerInput(initialURL: Self.photoURLs[number - 1], isRatingEnabled: true)
        return provider.makeViewController(.photoViewer(input: input, onDismiss: { _ in }))
    }

    private static func makeInMemoryContainer(_ model: any PersistentModel.Type) -> ModelContainer {
        let schema = Schema([model])
        return try! ModelContainer(
            for: schema,
            configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)]
        )
    }

    /// 一覧とビューアーの見栄えのため、星とカラーラベルをいくつか付ける
    private static func seed(ratingStore: PhotoRatingStore, colorLabelStore: ColorLabelStore) {
        let ratings = [1: 5, 2: 3, 3: 5, 5: 4, 8: 3, 9: 5, 12: 2, 14: 4, 17: 5, 21: 3]
        for (number, rating) in ratings {
            ratingStore.setRating(rating, for: photoURLs[number - 1])
        }
        let labels: [Int: PhotoColorLabel] = [1: .red, 3: .red, 5: .pink, 9: .yellow, 14: .red, 17: .pink]
        for (number, label) in labels {
            colorLabelStore.setLabel(label, for: photoURLs[number - 1])
        }
    }
}
#endif
