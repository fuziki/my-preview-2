import Core
import FileBrowser
import PhotoViewer
import UIKit

/// ScreenProvidingの実体。ScreenTypeに対応するViewControllerを生成する。
/// AppContainerが所有するサービス・ストアをコンストラクタ注入で受け取り、各画面の依存を組み立てる。
final class AppScreenProvider: ScreenProviding {

    // MARK: - 依存

    private let fileSystemService: any FileSystemServiceProtocol
    private let imageLoaderService: any ImageLoaderServiceProtocol
    private let exifService: any ExifServiceProtocol
    private let thumbnailService: any ThumbnailServiceProtocol
    private let savedDateStore: any SavedDateStoreProtocol
    private let ratingStore: any PhotoRatingStoreProtocol
    private let colorLabelStore: any ColorLabelStoreProtocol
    private let keywordPeriodStore: any KeywordPeriodStoreProtocol
    private let settingsStore: any UserDefaultsSettingsStoreProtocol<UserDefaultsSettings>
    private let photoCollectionStore: any PhotoCollectionStoreProtocol
    private let appIconService: any AppIconServiceProtocol

    // MARK: - 初期化

    init(
        fileSystemService: any FileSystemServiceProtocol,
        imageLoaderService: any ImageLoaderServiceProtocol,
        exifService: any ExifServiceProtocol,
        thumbnailService: any ThumbnailServiceProtocol,
        savedDateStore: any SavedDateStoreProtocol,
        ratingStore: any PhotoRatingStoreProtocol,
        colorLabelStore: any ColorLabelStoreProtocol,
        keywordPeriodStore: any KeywordPeriodStoreProtocol,
        settingsStore: any UserDefaultsSettingsStoreProtocol<UserDefaultsSettings>,
        photoCollectionStore: any PhotoCollectionStoreProtocol,
        appIconService: any AppIconServiceProtocol
    ) {
        self.fileSystemService = fileSystemService
        self.imageLoaderService = imageLoaderService
        self.exifService = exifService
        self.thumbnailService = thumbnailService
        self.savedDateStore = savedDateStore
        self.ratingStore = ratingStore
        self.colorLabelStore = colorLabelStore
        self.keywordPeriodStore = keywordPeriodStore
        self.settingsStore = settingsStore
        self.photoCollectionStore = photoCollectionStore
        self.appIconService = appIconService
    }

    // MARK: - ScreenProviding

    func makeViewController(_ screen: ScreenType) -> UIViewController {
        switch screen {
        case .fileBrowser:
            return makeFileBrowserViewController()

        case .photoViewer(let input, let onDismiss):
            return makePhotoViewerViewController(input: input, onDismiss: onDismiss)

        case .fileBrowserFilter(let ratingFilter, let colorLabelFilter, let savedFilter, let captureDateFilter, let onChange):
            return FileBrowserFilterViewController(
                ratingFilter: ratingFilter,
                colorLabelFilter: colorLabelFilter,
                savedFilter: savedFilter,
                captureDateFilter: captureDateFilter,
                onChange: onChange
            )

        case .fileBrowserKeywordPeriods:
            return FileBrowserKeywordPeriodsViewController(keywordPeriodStore: keywordPeriodStore)

        case .fileBrowserAdvancedSettings(
            let isRatingEnabled,
            let isRatingOnSaveEnabled,
            let pipAutoAdvanceIntervalSeconds,
            let buttonAutoAdvanceIntervalMilliseconds,
            let overlayButtonSize,
            let onRatingEnabledChange,
            let onRatingOnSaveEnabledChange,
            let onPipAutoAdvanceIntervalSecondsChange,
            let onButtonAutoAdvanceIntervalMillisecondsChange,
            let onOverlayButtonSizeChange,
            let onClearCacheRequested
        ):
            return FileBrowserAdvancedSettingsViewController(
                dependencies: FileBrowserAdvancedSettingsDependencies(appIconService: appIconService),
                isRatingEnabled: isRatingEnabled,
                isRatingOnSaveEnabled: isRatingOnSaveEnabled,
                pipAutoAdvanceIntervalSeconds: pipAutoAdvanceIntervalSeconds,
                buttonAutoAdvanceIntervalMilliseconds: buttonAutoAdvanceIntervalMilliseconds,
                overlayButtonSize: overlayButtonSize,
                onRatingEnabledChange: onRatingEnabledChange,
                onRatingOnSaveEnabledChange: onRatingOnSaveEnabledChange,
                onPipAutoAdvanceIntervalSecondsChange: onPipAutoAdvanceIntervalSecondsChange,
                onButtonAutoAdvanceIntervalMillisecondsChange: onButtonAutoAdvanceIntervalMillisecondsChange,
                onOverlayButtonSizeChange: onOverlayButtonSizeChange,
                onClearCacheRequested: onClearCacheRequested
            )

        case .fileBrowserBulkSave(let urls, let onURLSaved):
            let dependencies = FileBrowserBulkSaveDependencies(
                photoLibrary: PhotoLibraryService(
                    settings: settingsStore,
                    ratingStore: ratingStore,
                    keywordPeriodStore: keywordPeriodStore
                ),
                savedDateStore: savedDateStore,
                hapticsService: HapticsService()
            )
            return FileBrowserBulkSaveViewController(urls: urls, dependencies: dependencies, onURLSaved: onURLSaved)
        }
    }

    // MARK: - private

    /// FileBrowserViewControllerを生成する。
    private func makeFileBrowserViewController() -> UIViewController {
        let dependencies = FileBrowserDependencies(
            fileSystemService: fileSystemService,
            savedDateStore: savedDateStore,
            ratingStore: ratingStore,
            colorLabelStore: colorLabelStore,
            settings: settingsStore,
            thumbnailService: thumbnailService,
            keywordPeriodStore: keywordPeriodStore,
            photoCollectionStore: photoCollectionStore
        )
        return FileBrowserViewController(
            dependencies: dependencies,
            screenProvider: self
        )
    }

    /// PhotoViewerViewControllerを生成する。
    private func makePhotoViewerViewController(input: PhotoViewerInput, onDismiss: @escaping (URL) -> Void) -> UIViewController {
        let dependencies = PhotoViewerDependencies(
            imageLoader: imageLoaderService,
            exifService: exifService,
            photoLibrary: PhotoLibraryService(
                settings: settingsStore,
                ratingStore: ratingStore,
                keywordPeriodStore: keywordPeriodStore
            ),
            savedDateStore: savedDateStore,
            ratingStore: ratingStore,
            colorLabelStore: colorLabelStore,
            hapticsService: HapticsService(),
            settings: settingsStore,
            photoCollectionStore: photoCollectionStore
        )
        let vc = PhotoViewerViewController(input: input, dependencies: dependencies)
        vc.onDismiss = onDismiss
        return vc
    }
}
