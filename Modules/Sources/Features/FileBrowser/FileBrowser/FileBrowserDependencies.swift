import Core
import Foundation

/// FileBrowserViewController / FileBrowserViewModel が必要とする依存関係をまとめたバンドル。
public struct FileBrowserDependencies {
    public let fileSystemService: any FileSystemServiceProtocol
    public let savedDateStore: any SavedDateStoreProtocol
    public let ratingStore: any PhotoRatingStoreProtocol
    public let colorLabelStore: any ColorLabelStoreProtocol
    public let settings: any UserDefaultsSettingsStoreProtocol<UserDefaultsSettings>
    public let thumbnailService: any ThumbnailServiceProtocol
    /// 期間ごとのセクション分割に使うキーワード期間の保存先
    public let keywordPeriodStore: any KeywordPeriodStoreProtocol
    /// フィルター済み写真リストの唯一の真実（SSOT）。PhotoViewerと同一インスタンスを共有する
    public let photoCollectionStore: any PhotoCollectionStoreProtocol

    public init(
        fileSystemService: any FileSystemServiceProtocol,
        savedDateStore: any SavedDateStoreProtocol,
        ratingStore: any PhotoRatingStoreProtocol,
        colorLabelStore: any ColorLabelStoreProtocol,
        settings: any UserDefaultsSettingsStoreProtocol<UserDefaultsSettings>,
        thumbnailService: any ThumbnailServiceProtocol,
        keywordPeriodStore: any KeywordPeriodStoreProtocol,
        photoCollectionStore: any PhotoCollectionStoreProtocol
    ) {
        self.fileSystemService = fileSystemService
        self.savedDateStore = savedDateStore
        self.ratingStore = ratingStore
        self.colorLabelStore = colorLabelStore
        self.settings = settings
        self.thumbnailService = thumbnailService
        self.keywordPeriodStore = keywordPeriodStore
        self.photoCollectionStore = photoCollectionStore
    }
}
