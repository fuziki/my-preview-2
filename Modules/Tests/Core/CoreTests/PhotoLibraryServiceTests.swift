import Foundation
import SwiftData
import Testing
@testable import Core

/// save(fileURL:)本体はPHPhotoLibrary依存のためテスト対象外。
/// findRawFile(for:)・makeSaveMetadata(for:)はPhotoKitに依存しない純粋なロジックなので直接検証する。
struct PhotoLibraryServiceTests {

    private func makeService(
        isRatingOnSaveEnabled: Bool = true,
        ratingStore: PhotoRatingStore? = nil,
        keywordPeriodStore: KeywordPeriodStore? = nil
    ) -> PhotoLibraryService {
        let defaults = UserDefaults(suiteName: "PhotoLibraryServiceTests.\(UUID().uuidString)")!
        let store = UserDefaultsSettingsStore<UserDefaultsSettings>(defaultValue: .default(), defaults: defaults)
        store.isRatingOnSaveEnabled = isRatingOnSaveEnabled
        return PhotoLibraryService(
            settings: store,
            ratingStore: ratingStore ?? makeRatingStore(),
            keywordPeriodStore: keywordPeriodStore ?? makeKeywordPeriodStore()
        )
    }

    private func makeRatingStore() -> PhotoRatingStore {
        let schema = Schema([PhotoRatingRecord.self])
        let container = try! ModelContainer(
            for: schema,
            configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)]
        )
        return PhotoRatingStore(modelContainer: container)
    }

    private func makeKeywordPeriodStore() -> KeywordPeriodStore {
        let schema = Schema([KeywordPeriodRecord.self])
        let container = try! ModelContainer(
            for: schema,
            configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)]
        )
        return KeywordPeriodStore(modelContainer: container)
    }

    private func makeTempDirectory() -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try! FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @Test
    func findRawFile_returnsNil_whenNoMatchingRawFile() {
        let service = makeService()
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let jpegURL = directory.appendingPathComponent("photo.jpg")
        FileManager.default.createFile(atPath: jpegURL.path, contents: Data())

        #expect(service.findRawFileForTest(for: jpegURL) == nil)
    }

    @Test
    func findRawFile_findsSameBaseName_withKnownRawExtension() {
        let service = makeService()
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let jpegURL = directory.appendingPathComponent("photo.jpg")
        let rawURL = directory.appendingPathComponent("photo.dng")
        FileManager.default.createFile(atPath: jpegURL.path, contents: Data())
        FileManager.default.createFile(atPath: rawURL.path, contents: Data())

        #expect(service.findRawFileForTest(for: jpegURL) == rawURL)
    }

    @Test
    func findRawFile_findsUppercaseExtension() {
        let service = makeService()
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let jpegURL = directory.appendingPathComponent("photo.jpg")
        let rawURL = directory.appendingPathComponent("photo.ARW")
        FileManager.default.createFile(atPath: jpegURL.path, contents: Data())
        FileManager.default.createFile(atPath: rawURL.path, contents: Data())

        #expect(service.findRawFileForTest(for: jpegURL) == rawURL)
    }

    @Test
    func findRawFile_ignoresFileWithDifferentBaseName() {
        let service = makeService()
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let jpegURL = directory.appendingPathComponent("photo.jpg")
        let unrelatedRawURL = directory.appendingPathComponent("other.dng")
        FileManager.default.createFile(atPath: jpegURL.path, contents: Data())
        FileManager.default.createFile(atPath: unrelatedRawURL.path, contents: Data())

        #expect(service.findRawFileForTest(for: jpegURL) == nil)
    }

    // MARK: - makeSaveMetadata

    /// 作成日時（撮影日時として扱う）を指定したJPEGファイルを作る
    private func makeJPEG(in directory: URL, creationDate: Date) -> URL {
        let url = directory.appendingPathComponent("photo.jpg")
        FileManager.default.createFile(atPath: url.path, contents: Data())
        try! FileManager.default.setAttributes([.creationDate: creationDate], ofItemAtPath: url.path)
        return url
    }

    @Test
    func makeSaveMetadata_includesRating_whenRatingOnSaveEnabled() {
        let ratingStore = makeRatingStore()
        let service = makeService(isRatingOnSaveEnabled: true, ratingStore: ratingStore)
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = makeJPEG(in: directory, creationDate: Date())
        ratingStore.setRating(4, for: url)

        #expect(service.makeSaveMetadataForTest(for: url).rating == 4)
    }

    @Test
    func makeSaveMetadata_excludesRating_whenRatingOnSaveDisabled() {
        let ratingStore = makeRatingStore()
        let service = makeService(isRatingOnSaveEnabled: false, ratingStore: ratingStore)
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = makeJPEG(in: directory, creationDate: Date())
        ratingStore.setRating(4, for: url)

        #expect(service.makeSaveMetadataForTest(for: url).rating == 0)
    }

    @Test
    func makeSaveMetadata_collectsKeywordsOfAllPeriodsContainingCaptureDate() {
        let periodStore = makeKeywordPeriodStore()
        let service = makeService(keywordPeriodStore: periodStore)
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let captureDate = Date(timeIntervalSince1970: 1_000_000)
        let url = makeJPEG(in: directory, creationDate: captureDate)
        // 重複する2期間（どちらも該当）と、範囲外の1期間
        periodStore.save(KeywordPeriod(name: "旅行", start: captureDate.addingTimeInterval(-3600), end: captureDate.addingTimeInterval(3600)))
        periodStore.save(KeywordPeriod(name: "夕焼け", start: captureDate.addingTimeInterval(-60), end: captureDate.addingTimeInterval(60)))
        periodStore.save(KeywordPeriod(name: "別の日", start: captureDate.addingTimeInterval(7200), end: captureDate.addingTimeInterval(9000)))

        #expect(Set(service.makeSaveMetadataForTest(for: url).keywords) == ["旅行", "夕焼け"])
    }

    @Test
    func makeSaveMetadata_hasNoKeywords_whenNoPeriodMatches() {
        let periodStore = makeKeywordPeriodStore()
        let service = makeService(keywordPeriodStore: periodStore)
        let directory = makeTempDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let captureDate = Date(timeIntervalSince1970: 1_000_000)
        let url = makeJPEG(in: directory, creationDate: captureDate)
        periodStore.save(KeywordPeriod(name: "別の日", start: captureDate.addingTimeInterval(7200), end: captureDate.addingTimeInterval(9000)))

        #expect(service.makeSaveMetadataForTest(for: url).keywords.isEmpty)
    }

    @Test
    func makeSaveMetadata_hasNoKeywords_whenCaptureDateUnavailable() {
        let periodStore = makeKeywordPeriodStore()
        let service = makeService(keywordPeriodStore: periodStore)
        periodStore.save(KeywordPeriod(name: "全期間", start: .distantPast, end: .distantFuture))
        // 存在しないファイルは作成日時を取得できない
        let missingURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).jpg")

        #expect(service.makeSaveMetadataForTest(for: missingURL).keywords.isEmpty)
    }
}
