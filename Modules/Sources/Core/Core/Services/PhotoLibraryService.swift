import Photos

public enum PhotoLibraryError: Error {
    case unauthorized
}

public protocol PhotoLibraryServiceProtocol {
    func save(fileURL: URL) async throws
}

/// 保存時には、アプリで設定した星（設定でオンの場合）と、撮影日時が入る期間の名前（キーワード）を
/// メタデータとして付与する。どちらもiOS 27以降でのみ反映され、それ未満では何もしない。
public final class PhotoLibraryService: PhotoLibraryServiceProtocol {
    private let settings: any UserDefaultsSettingsStoreProtocol<UserDefaultsSettings>
    private let ratingStore: any PhotoRatingStoreProtocol
    private let keywordPeriodStore: any KeywordPeriodStoreProtocol

    public init(
        settings: any UserDefaultsSettingsStoreProtocol<UserDefaultsSettings>,
        ratingStore: any PhotoRatingStoreProtocol,
        keywordPeriodStore: any KeywordPeriodStoreProtocol
    ) {
        self.settings = settings
        self.ratingStore = ratingStore
        self.keywordPeriodStore = keywordPeriodStore
    }

    public func save(fileURL: URL) async throws {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else {
            throw PhotoLibraryError.unauthorized
        }

        let rawURL = settings.saveFormat == .jpegAndRaw ? findRawFile(for: fileURL) : nil

        try await performSave(jpegURL: fileURL, rawURL: rawURL, metadata: makeSaveMetadata(for: fileURL))
    }

    /// 保存時に付与するメタデータを組み立てる。
    /// 星は設定がオンのときのみ。キーワードは撮影日時（ファイルの作成日時）が取れて、
    /// かつ該当する期間がある場合のみで、取れなければキーワードなしとする。
    private func makeSaveMetadata(for url: URL) -> PhotoSaveMetadata {
        let rating = settings.isRatingOnSaveEnabled ? ratingStore.rating(for: url) : 0
        var keywords: [String] = []
        if let captureDate = (try? url.resourceValues(forKeys: [.creationDateKey]))?.creationDate {
            keywords = keywordPeriodStore.allPeriods().keywords(at: captureDate)
        }
        return PhotoSaveMetadata(rating: rating, keywords: keywords)
    }

    // defaultIsolation(MainActor.self) により @MainActor 隔離されたクロージャを
    // Photos フレームワークのスレッドから呼び出すと actor 隔離違反でクラッシュするため nonisolated にする
    private nonisolated func performSave(jpegURL: URL, rawURL: URL?, metadata: PhotoSaveMetadata) async throws {
        try await PHPhotoLibrary.shared().performChanges {
            let options = PHAssetResourceCreationOptions()
            options.originalFilename = jpegURL.lastPathComponent
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, fileURL: jpegURL, options: options)

            if let rawURL {
                let rawOptions = PHAssetResourceCreationOptions()
                rawOptions.originalFilename = rawURL.lastPathComponent
                request.addResource(with: .alternatePhoto, fileURL: rawURL, options: rawOptions)
            }

            if #available(iOS 27.0, *) {
                Self.apply(metadata, to: request)
            }
        }
    }

    /// 星とキーワードを新規アセットの作成リクエストへ設定する（iOS 27以降）
    @available(iOS 27.0, *)
    private nonisolated static func apply(_ metadata: PhotoSaveMetadata, to request: PHAssetCreationRequest) {
        // 星0は未設定のまま（付与しない）
        let ratings: [PHAsset.Rating] = [.unset, .one, .two, .three, .four, .five]
        if ratings.indices.contains(metadata.rating), metadata.rating > 0 {
            request.rating = ratings[metadata.rating]
        }
        for keyword in metadata.keywords {
            request.addKeyword(keyword)
        }
    }

    /// JPEGと同じディレクトリ内から同名のRAWファイルを探す
    private func findRawFile(for jpegURL: URL) -> URL? {
        let directory = jpegURL.deletingLastPathComponent()
        let baseName = jpegURL.deletingPathExtension().lastPathComponent
        let rawExtensions = ["dng", "arw", "cr2", "cr3", "nef", "orf", "raf", "rw2", "pef", "srw", "3fr"]

        for ext in rawExtensions {
            let rawURL = directory.appendingPathComponent(baseName).appendingPathExtension(ext)
            if FileManager.default.fileExists(atPath: rawURL.path) {
                return rawURL
            }
            // 大文字の拡張子も検索する
            let rawURLUpper = directory.appendingPathComponent(baseName).appendingPathExtension(ext.uppercased())
            if FileManager.default.fileExists(atPath: rawURLUpper.path) {
                return rawURLUpper
            }
        }
        return nil
    }

    /// makeSaveMetadataをテストから直接検証するためのinternal公開口。モジュール外には公開しない
    func makeSaveMetadataForTest(for url: URL) -> PhotoSaveMetadata {
        makeSaveMetadata(for: url)
    }

    /// findRawFileをテストから直接検証するためのinternal公開口。モジュール外には公開しない
    func findRawFileForTest(for jpegURL: URL) -> URL? {
        findRawFile(for: jpegURL)
    }
}
