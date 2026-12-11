import Core
import Foundation
import MocksForTest
import Testing
@testable import FileBrowser

// MARK: - テスト

struct FileBrowserViewModelTests {

    let fileSystemService: MockFileSystemService
    let settings: MockUserDefaultsSettingsStore
    let savedDateStore: MockSavedDateStore
    let ratingStore: MockPhotoRatingStore
    let colorLabelStore: MockColorLabelStore
    let thumbnailService: MockThumbnailService
    let keywordPeriodStore: MockKeywordPeriodStore
    /// フィルター済み写真リストの唯一の真実（SSOT）。PhotoViewerと共有する体でFileBrowserViewModelが書き込む
    let photoCollectionStore: PhotoCollectionStore
    let viewModel: FileBrowserViewModel

    init() {
        fileSystemService = MockFileSystemService()
        settings = MockUserDefaultsSettingsStore()
        savedDateStore = MockSavedDateStore()
        ratingStore = MockPhotoRatingStore()
        colorLabelStore = MockColorLabelStore()
        thumbnailService = MockThumbnailService()
        keywordPeriodStore = MockKeywordPeriodStore()
        photoCollectionStore = PhotoCollectionStore()
        viewModel = FileBrowserViewModel(dependencies: FileBrowserDependencies(
            fileSystemService: fileSystemService,
            savedDateStore: savedDateStore,
            ratingStore: ratingStore,
            colorLabelStore: colorLabelStore,
            settings: settings,
            thumbnailService: thumbnailService,
            keywordPeriodStore: keywordPeriodStore,
            photoCollectionStore: photoCollectionStore
        ))
    }

    /// 現在のモックを使ってDependenciesを組み立てるヘルパー
    private func makeDependencies() -> FileBrowserDependencies {
        FileBrowserDependencies(
            fileSystemService: fileSystemService,
            savedDateStore: savedDateStore,
            ratingStore: ratingStore,
            colorLabelStore: colorLabelStore,
            settings: settings,
            thumbnailService: thumbnailService,
            keywordPeriodStore: keywordPeriodStore,
            photoCollectionStore: photoCollectionStore
        )
    }

    /// 現在のモックを使ってViewModelを生成し直すヘルパー（設定復元のテストに使用）
    private func makeViewModel() -> FileBrowserViewModel {
        FileBrowserViewModel(dependencies: makeDependencies())
    }

    // MARK: - 初期状態

    @Test
    func initialState_defaultValues() {
        #expect(viewModel.items == [])
        #expect(viewModel.sections.isEmpty)
        #expect(viewModel.hasFolder == false)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.folderName == nil)
        #expect(viewModel.viewMode == .grid)
        #expect(viewModel.saveFormat == .jpeg)
        #expect(viewModel.lastViewedItemID == nil)
    }

    // MARK: - selectFolder

    @Test
    func selectFolder_setsHasFolderTrue() async {
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.hasFolder == true)
    }

    @Test
    func selectFolder_setsFolderName() async {
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp/Photos"))
        #expect(viewModel.folderName == "Photos")
    }

    @Test
    func selectFolder_loadsReturnedItems() async {
        let expectedItems = [FileItem(url: URL(fileURLWithPath: "/tmp/a.jpg"), captureDate: Date())]
        fileSystemService.stubbedItems = expectedItems
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.items == expectedItems)
    }

    @Test
    func selectFolder_callsFileSystemService() async {
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(fileSystemService.scanCallCount == 1)
    }

    @Test
    func selectFolder_isLoadingFalseAfterCompletion() async {
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.isLoading == false)
    }

    // MARK: - saveLastViewed

    @Test
    func saveLastViewed_updatesLastViewedItemID() async {
        let itemURL = URL(fileURLWithPath: "/tmp/photo.jpg")
        let item = FileItem(url: itemURL)
        fileSystemService.stubbedItems = [item]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        viewModel.saveLastViewed(url: itemURL)

        #expect(viewModel.lastViewedItemID == item.id)
    }

    @Test
    func saveLastViewed_persistsToStorage() async {
        let itemURL = URL(fileURLWithPath: "/tmp/photo.jpg")
        fileSystemService.stubbedItems = [FileItem(url: itemURL)]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        viewModel.saveLastViewed(url: itemURL)

        #expect(settings.lastViewedEntries == [
            DirectoryLastViewedEntry(directoryPath: "/tmp", fileName: itemURL.lastPathComponent),
        ])
    }

    @Test
    func saveLastViewed_lastViewedItem_returnsMatchingItem() async {
        let itemURL = URL(fileURLWithPath: "/tmp/photo.jpg")
        fileSystemService.stubbedItems = [FileItem(url: itemURL)]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        viewModel.saveLastViewed(url: itemURL)

        #expect(viewModel.lastViewedItem?.url == itemURL)
    }

    @Test
    func saveLastViewed_keepsSeparateEntry_perDirectory() async {
        let firstURL = URL(fileURLWithPath: "/tmp/a/photo.jpg")
        fileSystemService.stubbedItems = [FileItem(url: firstURL)]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp/a"))
        viewModel.saveLastViewed(url: firstURL)

        let secondURL = URL(fileURLWithPath: "/tmp/b/photo2.jpg")
        fileSystemService.stubbedItems = [FileItem(url: secondURL)]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp/b"))
        viewModel.saveLastViewed(url: secondURL)

        #expect(settings.lastViewedEntries == [
            DirectoryLastViewedEntry(directoryPath: "/tmp/a", fileName: "photo.jpg"),
            DirectoryLastViewedEntry(directoryPath: "/tmp/b", fileName: "photo2.jpg"),
        ])
    }

    // MARK: - consumeHasFolderChanged

    @Test
    func consumeHasFolderChanged_returnsFalse_initially() {
        #expect(viewModel.consumeHasFolderChanged() == false)
    }

    @Test
    func consumeHasFolderChanged_returnsTrue_afterFolderSelected() async {
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.consumeHasFolderChanged() == true)
    }

    @Test
    func consumeHasFolderChanged_returnsFalse_afterAlreadyConsumed() async {
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        _ = viewModel.consumeHasFolderChanged() // 1回目で消費
        #expect(viewModel.consumeHasFolderChanged() == false)
    }

    // MARK: - sectionTitle

    @Test
    func sectionTitle_returnsNonEmptyString_forValidDate() {
        #expect(viewModel.sectionTitle(for: .init(dateKey: "2024-01-15")).isEmpty == false)
    }

    @Test
    func sectionTitle_containsYear_forValidDate() {
        #expect(viewModel.sectionTitle(for: .init(dateKey: "2024-01-15")).contains("2024"))
    }

    @Test
    func sectionTitle_returnsInputKey_forInvalidDate() {
        let invalidKey = "invalid-date"
        #expect(viewModel.sectionTitle(for: .init(dateKey: invalidKey)) == invalidKey)
    }

    // MARK: - updateSections（selectFolder経由で間接テスト）

    @Test
    func selectFolder_updatesSections_singleDate() async {
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: URL(fileURLWithPath: "/tmp/a.jpg"), captureDate: date),
            FileItem(url: URL(fileURLWithPath: "/tmp/b.jpg"), captureDate: date),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.sections.count == 1)
    }

    @Test
    func selectFolder_updatesSections_multipleDates() async {
        let date1 = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        let date2 = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 11))!
        fileSystemService.stubbedItems = [
            FileItem(url: URL(fileURLWithPath: "/tmp/a.jpg"), captureDate: date1),
            FileItem(url: URL(fileURLWithPath: "/tmp/b.jpg"), captureDate: date2),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.sections.count == 2)
    }

    @Test
    func selectFolder_sectionItems_countMatchesItems() async throws {
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: URL(fileURLWithPath: "/tmp/a.jpg"), captureDate: date),
            FileItem(url: URL(fileURLWithPath: "/tmp/b.jpg"), captureDate: date),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        let section = try #require(viewModel.sections.first)
        #expect(section.items.count == 2)
    }

    // MARK: - 期間ごとのセクション分割

    private func date(day: Int, hour: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: day, hour: hour))!
    }

    private func period(_ name: String, from start: Date, to end: Date) -> KeywordPeriod {
        KeywordPeriod(name: name, start: start, end: end)
    }

    private func item(_ name: String, at date: Date) -> FileItem {
        FileItem(url: URL(fileURLWithPath: "/tmp/\(name).jpg"), captureDate: date)
    }

    @Test
    func sections_noPeriod_splitsOnlyByDate() async {
        fileSystemService.stubbedItems = [item("a", at: date(day: 1)), item("b", at: date(day: 2))]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        #expect(viewModel.sections.map(\.id.periodNames) == [[], []])
        #expect(viewModel.sectionTitle(for: viewModel.sections[0].id) == viewModel.sectionTitle(for: .init(dateKey: "2024-03-01")))
    }

    @Test
    func sections_overlappingPeriods_splitIntoA_AB_B() async {
        // A: 1〜5日、B: 3〜8日。1〜2日=A、3〜5日=A+B、6〜8日=B
        keywordPeriodStore.periods = [
            period("A", from: date(day: 1, hour: 0), to: date(day: 5, hour: 23)),
            period("B", from: date(day: 3, hour: 0), to: date(day: 8, hour: 23)),
        ]
        fileSystemService.stubbedItems = (1...8).map { item("p\($0)", at: date(day: $0)) }
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        let names = viewModel.sections.map(\.id.periodNames)
        #expect(names == [["A"], ["A"], ["A", "B"], ["A", "B"], ["A", "B"], ["B"], ["B"], ["B"]])
    }

    @Test
    func sections_periodChangeWithinSameDay_splitsSection() async {
        // 同じ日でも期間の組み合わせが変わる位置で区切る
        keywordPeriodStore.periods = [period("A", from: date(day: 1, hour: 10), to: date(day: 1, hour: 12))]
        fileSystemService.stubbedItems = [
            item("a", at: date(day: 1, hour: 9)),
            item("b", at: date(day: 1, hour: 11)),
            item("c", at: date(day: 1, hour: 15)),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        #expect(viewModel.sections.map(\.id.periodNames) == [[], ["A"], []])
        #expect(viewModel.sections.map(\.items.count) == [1, 1, 1])
    }

    @Test
    func sections_recurringCombination_keepsOrderWithUniqueIDs() async {
        // A: 9〜15時、B: 11〜13時。A → A+B → A の順になり、同名のAセクションもIDは別になる
        keywordPeriodStore.periods = [
            period("A", from: date(day: 1, hour: 9), to: date(day: 1, hour: 15)),
            period("B", from: date(day: 1, hour: 11), to: date(day: 1, hour: 13)),
        ]
        fileSystemService.stubbedItems = [
            item("a", at: date(day: 1, hour: 10)),
            item("b", at: date(day: 1, hour: 12)),
            item("c", at: date(day: 1, hour: 14)),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        let sections = viewModel.sections
        #expect(sections.map(\.id.periodNames) == [["A"], ["A", "B"], ["A"]])
        #expect(Set(sections.map(\.id)).count == 3)
        #expect(viewModel.sectionTitle(for: sections[0].id) == viewModel.sectionTitle(for: sections[2].id))
        // 並び順は撮影日順のまま
        #expect(viewModel.items.map(\.name) == ["a.jpg", "b.jpg", "c.jpg"])
    }

    @Test
    func sectionTitle_withPeriods_appendsPeriodNames() {
        let title = viewModel.sectionTitle(for: .init(dateKey: "2024-01-15", periodNames: ["A", "B"]))
        #expect(title.hasSuffix(" · A, B"))
    }

    @Test
    func refreshKeywordPeriods_rebuildsSections() async {
        fileSystemService.stubbedItems = [item("a", at: date(day: 1))]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.sections.first?.id.periodNames == [])

        keywordPeriodStore.periods = [period("A", from: date(day: 1, hour: 0), to: date(day: 1, hour: 23))]
        viewModel.refreshKeywordPeriods()

        #expect(viewModel.sections.first?.id.periodNames == ["A"])
    }

    // MARK: - photoCollectionStore（SSOT）連携

    @Test
    func selectFolder_publishesItemsToPhotoCollectionStore() async {
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: URL(fileURLWithPath: "/tmp/a.jpg"), captureDate: date),
            FileItem(url: URL(fileURLWithPath: "/tmp/b.jpg"), captureDate: date.addingTimeInterval(60)),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(photoCollectionStore.urls == viewModel.items.map(\.url))
    }

    @Test
    func ratingFilter_change_updatesPhotoCollectionStore() async {
        let rated3 = URL(fileURLWithPath: "/tmp/a.jpg")
        let rated1 = URL(fileURLWithPath: "/tmp/b.jpg")
        ratingStore.setRating(3, for: rated3)
        ratingStore.setRating(1, for: rated1)
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: rated3, captureDate: date),
            FileItem(url: rated1, captureDate: date.addingTimeInterval(60)),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(photoCollectionStore.urls == [rated3, rated1])

        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = RatingFilter(stars: 2, comparison: .atLeast)

        #expect(photoCollectionStore.urls == [rated3])
        #expect(photoCollectionStore.urls == viewModel.items.map(\.url))
    }

    @Test
    func refreshRatingsAndLabels_resyncsPhotoCollectionStore() async {
        let rated3 = URL(fileURLWithPath: "/tmp/a.jpg")
        let rated1 = URL(fileURLWithPath: "/tmp/b.jpg")
        ratingStore.setRating(3, for: rated3)
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: rated3, captureDate: date),
            FileItem(url: rated1, captureDate: date.addingTimeInterval(60)),
        ]
        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = RatingFilter(stars: 2, comparison: .atLeast)
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(photoCollectionStore.urls == [rated3])

        // PhotoViewer側でSSOTからrated3が除去された状況を模す（フィルター外れによる自動除去を想定）
        photoCollectionStore.remove(url: rated3)
        #expect(photoCollectionStore.urls.isEmpty)

        // FileBrowserへ戻った際の再読み込みで、フィルタ条件から再計算した結果と一致するように再公開される
        ratingStore.setRating(5, for: rated1)
        viewModel.refreshRatingsAndLabels()

        #expect(photoCollectionStore.urls == [rated3, rated1])
        #expect(photoCollectionStore.urls == viewModel.items.map(\.url))
    }

    // MARK: - makeMenuData

    @Test
    func makeMenuData_showsLastViewed_whenLastViewedItemExists() async {
        let itemURL = URL(fileURLWithPath: "/tmp/photo.jpg")
        fileSystemService.stubbedItems = [FileItem(url: itemURL)]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        viewModel.saveLastViewed(url: itemURL)

        #expect(viewModel.makeMenuData().showsLastViewed == true)
    }

    @Test
    func makeMenuData_doesNotShowLastViewed_whenNoLastViewed() {
        #expect(viewModel.makeMenuData().showsLastViewed == false)
    }

    @Test
    func makeMenuData_sectionsCount_matchesSections() async {
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: URL(fileURLWithPath: "/tmp/a.jpg"), captureDate: date),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        let data = viewModel.makeMenuData()
        #expect(data.sections.count == viewModel.sections.count)
    }

    @Test
    func makeMenuData_sectionTitle_containsItemCount() async {
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: URL(fileURLWithPath: "/tmp/a.jpg"), captureDate: date),
            FileItem(url: URL(fileURLWithPath: "/tmp/b.jpg"), captureDate: date),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))

        // タイトルには "2枚" が含まれるはず
        #expect(viewModel.makeMenuData().sections[0].title.contains("2"))
    }

    // MARK: - UserDefaultsSettingsStore連携

    @Test
    func viewMode_persistsToStorage_onChange() {
        viewModel.viewMode = .list
        #expect(settings.viewMode == .list)
    }

    @Test
    func saveFormat_persistsToStorage_onChange() {
        viewModel.saveFormat = .jpegAndRaw
        #expect(settings.saveFormat == .jpegAndRaw)
    }

    @Test
    func init_restoresViewMode_fromStorage() {
        settings.viewMode = .list
        let vm = makeViewModel()
        #expect(vm.viewMode == .list)
    }

    @Test
    func init_restoresSaveFormat_fromStorage() {
        settings.saveFormat = .jpegAndRaw
        let vm = makeViewModel()
        #expect(vm.saveFormat == .jpegAndRaw)
    }

    @Test
    func init_defaultsToGridViewMode_whenStorageEmpty() {
        #expect(viewModel.viewMode == .grid)
    }

    @Test
    func init_defaultsToJpegSaveFormat_whenStorageEmpty() {
        #expect(viewModel.saveFormat == .jpeg)
    }

    // MARK: - グリッド列数

    @Test
    func init_defaultsToThreeColumns_whenStorageEmpty() {
        #expect(viewModel.gridColumnCount == 3)
    }

    @Test
    func gridColumnCount_persistsToStorage_onChange() {
        viewModel.gridColumnCount = 4
        #expect(settings.gridColumnCount == 4)
    }

    @Test
    func init_restoresGridColumnCount_fromStorage() {
        settings.gridColumnCount = 5
        let vm = makeViewModel()
        #expect(vm.gridColumnCount == 5)
    }

    @Test
    func init_clampsGridColumnCount_belowRange() {
        settings.gridColumnCount = 1
        let vm = makeViewModel()
        #expect(vm.gridColumnCount == FileBrowserViewModel.gridColumnCountRange.lowerBound)
    }

    @Test
    func init_clampsGridColumnCount_aboveRange() {
        settings.gridColumnCount = 10
        let vm = makeViewModel()
        #expect(vm.gridColumnCount == FileBrowserViewModel.gridColumnCountRange.upperBound)
    }

    // MARK: - resetToDefaults

    @Test
    func resetToDefaults_clearsSavedDateStore() {
        savedDateStore.setDate(Date(), for: URL(fileURLWithPath: "/tmp/a.jpg"))
        viewModel.resetToDefaults()
        #expect(savedDateStore.removeAllCallCount == 1)
        #expect(savedDateStore.dates.isEmpty)
    }

    @Test
    func resetToDefaults_clearsRatingStore() {
        ratingStore.setRating(3, for: URL(fileURLWithPath: "/tmp/a.jpg"))
        viewModel.resetToDefaults()
        #expect(ratingStore.removeAllCallCount == 1)
        #expect(ratingStore.ratings.isEmpty)
    }

    @Test
    func overlayButtonSize_defaultsToSmall_andPersistsToSettings() {
        #expect(viewModel.overlayButtonSize == .small)
        viewModel.overlayButtonSize = .large
        #expect(settings.overlayButtonSize == .large)
    }

    @Test
    func resetToDefaults_restoresOverlayButtonSizeToSmall() {
        viewModel.overlayButtonSize = .large
        viewModel.resetToDefaults()
        #expect(viewModel.overlayButtonSize == .small)
    }

    @Test
    func resetToDefaults_reenablesRatingAndClearsFilter() {
        viewModel.isRatingEnabled = false
        viewModel.ratingFilter = RatingFilter(stars: 3, comparison: .atLeast)
        viewModel.resetToDefaults()
        #expect(viewModel.isRatingEnabled == true)
        #expect(viewModel.ratingFilter == nil)
    }

    @Test
    func resetToDefaults_clearsCaptureDateFilter() {
        viewModel.captureDateFilter = CaptureDateFilter(start: Date(), end: nil)
        viewModel.resetToDefaults()
        #expect(viewModel.captureDateFilter == nil)
    }

    @Test
    func resetToDefaults_clearsSavedFilter() {
        viewModel.savedFilter = .savedOnly
        viewModel.resetToDefaults()
        #expect(viewModel.savedFilter == nil)
    }

    // MARK: - レーティング

    @Test
    func init_defaultsToRatingEnabled_whenStorageEmpty() {
        #expect(viewModel.isRatingEnabled == true)
        #expect(viewModel.ratingFilter == nil)
    }

    @Test
    func isRatingEnabled_persistsToStorage_onChange() {
        viewModel.isRatingEnabled = false
        #expect(settings.isRatingEnabled == false)
    }

    @Test
    func init_restoresIsRatingEnabled_fromStorage() {
        settings.isRatingEnabled = false
        let vm = makeViewModel()
        #expect(vm.isRatingEnabled == false)
    }

    @Test
    func ratingFilter_persistsToStorage_onChange() {
        viewModel.ratingFilter = RatingFilter(stars: 3, comparison: .atLeast)
        #expect(settings.ratingFilter == RatingFilter(stars: 3, comparison: .atLeast))
    }

    @Test
    func init_restoresRatingFilter_fromStorage() {
        settings.ratingFilter = RatingFilter(stars: 2, comparison: .exactly)
        let vm = makeViewModel()
        #expect(vm.ratingFilter == RatingFilter(stars: 2, comparison: .exactly))
    }

    @Test
    func rating_returnsStoredRating_afterFolderLoad() async {
        let itemURL = URL(fileURLWithPath: "/tmp/a.jpg")
        ratingStore.setRating(4, for: itemURL)
        fileSystemService.stubbedItems = [FileItem(url: itemURL)]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.rating(for: itemURL) == 4)
    }

    // MARK: - レーティングフィルター適用

    /// 星3・星1・星0の3枚を読み込むヘルパー
    private func loadRatedItems() async -> (rated3: URL, rated1: URL, unrated: URL) {
        let rated3 = URL(fileURLWithPath: "/tmp/a.jpg")
        let rated1 = URL(fileURLWithPath: "/tmp/b.jpg")
        let unrated = URL(fileURLWithPath: "/tmp/c.jpg")
        ratingStore.setRating(3, for: rated3)
        ratingStore.setRating(1, for: rated1)
        // ソート順を決定的にするため撮影時刻をずらす（同日内で昇順）
        let date = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10, hour: 10))!
        fileSystemService.stubbedItems = [
            FileItem(url: rated3, captureDate: date),
            FileItem(url: rated1, captureDate: date.addingTimeInterval(60)),
            FileItem(url: unrated, captureDate: date.addingTimeInterval(120)),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        return (rated3, rated1, unrated)
    }

    @Test
    func ratingFilter_atLeast_filtersItems() async {
        let (rated3, _, _) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = RatingFilter(stars: 2, comparison: .atLeast)
        #expect(viewModel.items.map(\.url) == [rated3])
    }

    @Test
    func ratingFilter_atMost_filtersItems() async {
        let (_, rated1, unrated) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = RatingFilter(stars: 1, comparison: .atMost)
        #expect(viewModel.items.map(\.url) == [rated1, unrated])
    }

    @Test
    func ratingFilter_exactly_filtersItems() async {
        let (_, _, unrated) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = RatingFilter(stars: 0, comparison: .exactly)
        #expect(viewModel.items.map(\.url) == [unrated])
    }

    @Test
    func ratingFilter_notApplied_whenRatingDisabled() async {
        _ = await loadRatedItems()
        viewModel.isRatingEnabled = false
        viewModel.ratingFilter = RatingFilter(stars: 5, comparison: .exactly)
        #expect(viewModel.items.count == 3)
    }

    @Test
    func ratingFilter_nil_showsAllItems() async {
        _ = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = nil
        #expect(viewModel.items.count == 3)
    }

    @Test
    func refreshRatingsAndLabels_reflectsStoreChanges() async {
        let (rated3, rated1, _) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = RatingFilter(stars: 2, comparison: .atLeast)
        #expect(viewModel.items.map(\.url) == [rated3])

        // ビューアー側での変更を想定してストアを直接更新する
        ratingStore.setRating(5, for: rated1)
        viewModel.refreshRatingsAndLabels()
        #expect(viewModel.items.map(\.url) == [rated3, rated1])
    }

    @Test
    func markSaved_reflectsIntoUnsavedOnlyFilter_withoutReloadingRatingStore() async {
        let (rated3, rated1, unrated) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.savedFilter = .unsavedOnly
        #expect(viewModel.items.map(\.url) == [rated3, rated1, unrated])

        // 全て保存フローを想定し、ratingStore/colorLabelStoreには触れずmarkSavedのみ呼ぶ
        viewModel.markSaved(url: rated3, date: Date())
        #expect(viewModel.items.map(\.url) == [rated1, unrated])
    }

    // MARK: - カラーラベルフィルター

    @Test
    func colorLabelFilter_persistsToStorage_onChange() {
        viewModel.colorLabelFilter = [.green, .red]
        #expect(settings.colorLabelFilter == [.green, .red])
    }

    @Test
    func colorLabelFilter_emptySelection_removesStorageValue() {
        viewModel.colorLabelFilter = [.green]
        viewModel.colorLabelFilter = []
        #expect(settings.colorLabelFilter.isEmpty)
    }

    @Test
    func init_restoresColorLabelFilter_fromStorage() {
        settings.colorLabelFilter = [.blue, .white]
        let vm = makeViewModel()
        #expect(vm.colorLabelFilter == [.blue, .white])
    }

    @Test
    func colorLabel_returnsStoredLabel_afterFolderLoad() async {
        let itemURL = URL(fileURLWithPath: "/tmp/a.jpg")
        colorLabelStore.setLabel(.pink, for: itemURL)
        fileSystemService.stubbedItems = [FileItem(url: itemURL)]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        #expect(viewModel.colorLabel(for: itemURL) == .pink)
    }

    @Test
    func colorLabelFilter_filtersItems() async {
        let (rated3, rated1, unrated) = await loadRatedItems()
        colorLabelStore.setLabel(.green, for: rated3)
        colorLabelStore.setLabel(.red, for: rated1)
        viewModel.isRatingEnabled = true
        viewModel.refreshRatingsAndLabels()

        viewModel.colorLabelFilter = [.green]
        #expect(viewModel.items.map(\.url) == [rated3])

        viewModel.colorLabelFilter = [.green, .red]
        #expect(viewModel.items.map(\.url) == [rated3, rated1])

        // ラベル未設定の写真は非空フィルタに適合しない
        #expect(viewModel.items.map(\.url).contains(unrated) == false)
    }

    @Test
    func colorLabelFilter_emptySelection_showsAllItems() async {
        let (rated3, _, _) = await loadRatedItems()
        colorLabelStore.setLabel(.green, for: rated3)
        viewModel.isRatingEnabled = true
        viewModel.refreshRatingsAndLabels()
        viewModel.colorLabelFilter = []
        #expect(viewModel.items.count == 3)
    }

    @Test
    func colorLabelFilter_notApplied_whenRatingDisabled() async {
        let (rated3, _, _) = await loadRatedItems()
        colorLabelStore.setLabel(.green, for: rated3)
        viewModel.isRatingEnabled = false
        viewModel.refreshRatingsAndLabels()
        viewModel.colorLabelFilter = [.blue]
        #expect(viewModel.items.count == 3)
    }

    @Test
    func combinedFilter_requiresBothRatingAndColorMatch() async {
        // rated3は星3、rated1は星1。rated3とrated1に緑ラベルを付ける
        let (rated3, rated1, _) = await loadRatedItems()
        colorLabelStore.setLabel(.green, for: rated3)
        colorLabelStore.setLabel(.green, for: rated1)
        viewModel.isRatingEnabled = true
        viewModel.refreshRatingsAndLabels()

        // 星2以上 かつ 緑 → rated3のみ
        viewModel.ratingFilter = RatingFilter(stars: 2, comparison: .atLeast)
        viewModel.colorLabelFilter = [.green]
        #expect(viewModel.items.map(\.url) == [rated3])
    }

    // MARK: - 保存状態フィルター

    @Test
    func savedFilter_persistsToStorage_onChange() {
        viewModel.savedFilter = .savedOnly
        #expect(settings.savedFilter == .savedOnly)
    }

    @Test
    func init_restoresSavedFilter_fromStorage() {
        settings.savedFilter = .unsavedOnly
        let vm = makeViewModel()
        #expect(vm.savedFilter == .unsavedOnly)
    }

    @Test
    func savedFilter_savedOnly_filtersItems() async {
        let (rated3, rated1, unrated) = await loadRatedItems()
        savedDateStore.setDate(Date(), for: rated3)
        viewModel.isRatingEnabled = true
        viewModel.refreshRatingsAndLabels()

        viewModel.savedFilter = .savedOnly
        #expect(viewModel.items.map(\.url) == [rated3])
        #expect(viewModel.items.map(\.url).contains(rated1) == false)
        #expect(viewModel.items.map(\.url).contains(unrated) == false)
    }

    @Test
    func savedFilter_unsavedOnly_filtersItems() async {
        let (rated3, rated1, unrated) = await loadRatedItems()
        savedDateStore.setDate(Date(), for: rated3)
        viewModel.isRatingEnabled = true
        viewModel.refreshRatingsAndLabels()

        viewModel.savedFilter = .unsavedOnly
        #expect(viewModel.items.map(\.url) == [rated1, unrated])
    }

    @Test
    func savedFilter_notApplied_whenRatingDisabled() async {
        let (rated3, _, _) = await loadRatedItems()
        savedDateStore.setDate(Date(), for: rated3)
        viewModel.isRatingEnabled = false
        viewModel.refreshRatingsAndLabels()
        viewModel.savedFilter = .savedOnly
        #expect(viewModel.items.count == 3)
    }

    @Test
    func savedFilter_nil_showsAllItems() async {
        let (rated3, _, _) = await loadRatedItems()
        savedDateStore.setDate(Date(), for: rated3)
        viewModel.isRatingEnabled = true
        viewModel.refreshRatingsAndLabels()
        viewModel.savedFilter = nil
        #expect(viewModel.items.count == 3)
    }

    // MARK: - 撮影日時フィルター

    /// 撮影日時が10:00・10:01・10:02の3枚（loadRatedItemsと同じ並び）
    private var baseCaptureDate: Date {
        Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 10, hour: 10))!
    }

    @Test
    func captureDateFilter_persistsToStorage_onChange() {
        let filter = CaptureDateFilter(start: baseCaptureDate, end: nil)
        viewModel.captureDateFilter = filter
        #expect(settings.captureDateFilter == filter)
    }

    @Test
    func init_restoresCaptureDateFilter_fromStorage() {
        let filter = CaptureDateFilter(start: baseCaptureDate, end: baseCaptureDate.addingTimeInterval(60))
        settings.captureDateFilter = filter
        #expect(makeViewModel().captureDateFilter == filter)
    }

    @Test
    func captureDateFilter_start_filtersItemsFromStartInclusive() async {
        let (_, rated1, unrated) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.captureDateFilter = CaptureDateFilter(start: baseCaptureDate.addingTimeInterval(60), end: nil)
        #expect(viewModel.items.map(\.url) == [rated1, unrated])
    }

    @Test
    func captureDateFilter_end_filtersItemsUpToEndInclusive() async {
        let (rated3, rated1, _) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.captureDateFilter = CaptureDateFilter(start: nil, end: baseCaptureDate.addingTimeInterval(60))
        #expect(viewModel.items.map(\.url) == [rated3, rated1])
    }

    @Test
    func captureDateFilter_range_filtersItemsWithinRange() async {
        let (_, rated1, _) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.captureDateFilter = CaptureDateFilter(
            start: baseCaptureDate.addingTimeInterval(30),
            end: baseCaptureDate.addingTimeInterval(90)
        )
        #expect(viewModel.items.map(\.url) == [rated1])
    }

    @Test
    func captureDateFilter_excludesItemsWithoutCaptureDate() async {
        let withDate = URL(fileURLWithPath: "/tmp/a.jpg")
        let withoutDate = URL(fileURLWithPath: "/tmp/b.jpg")
        fileSystemService.stubbedItems = [
            FileItem(url: withDate, captureDate: baseCaptureDate),
            FileItem(url: withoutDate, captureDate: nil),
        ]
        await viewModel.selectFolder(URL(fileURLWithPath: "/tmp"))
        viewModel.isRatingEnabled = true
        viewModel.captureDateFilter = CaptureDateFilter(start: baseCaptureDate, end: nil)
        #expect(viewModel.items.map(\.url) == [withDate])
    }

    @Test
    func captureDateFilter_emptyFilter_showsAllItems() async {
        _ = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.captureDateFilter = CaptureDateFilter(start: nil, end: nil)
        #expect(viewModel.items.count == 3)
        #expect(viewModel.isFilterActive == false)
    }

    @Test
    func captureDateFilter_notApplied_whenRatingDisabled() async {
        _ = await loadRatedItems()
        viewModel.isRatingEnabled = false
        viewModel.captureDateFilter = CaptureDateFilter(start: baseCaptureDate.addingTimeInterval(3600), end: nil)
        #expect(viewModel.items.count == 3)
    }

    @Test
    func captureDateFilter_combinesWithRatingFilterAsAnd() async {
        let (rated3, _, _) = await loadRatedItems()
        viewModel.isRatingEnabled = true
        viewModel.ratingFilter = RatingFilter(stars: 1, comparison: .atLeast)
        viewModel.captureDateFilter = CaptureDateFilter(start: nil, end: baseCaptureDate.addingTimeInterval(30))
        #expect(viewModel.items.map(\.url) == [rated3])
    }

    @Test
    func resetToDefaults_clearsColorLabelStoreAndFilter() {
        colorLabelStore.setLabel(.green, for: URL(fileURLWithPath: "/tmp/a.jpg"))
        viewModel.colorLabelFilter = [.green]
        viewModel.resetToDefaults()
        #expect(colorLabelStore.removeAllCallCount == 1)
        #expect(colorLabelStore.labels.isEmpty)
        #expect(viewModel.colorLabelFilter.isEmpty)
    }
}

// MARK: - PhotoColorLabelテスト

struct PhotoColorLabelTests {

    @Test
    func filterRawValue_roundTrips() {
        let selection: Set<PhotoColorLabel> = [.yellow, .white, .green]
        #expect(Set(colorLabelFilterRawValue: selection.colorLabelFilterRawValue) == selection)
    }

    @Test
    func filterRawValue_usesCanonicalOrder() {
        let selection: Set<PhotoColorLabel> = [.white, .green]
        #expect(selection.colorLabelFilterRawValue == "green,white")
    }

    @Test
    func initWithFilterRawValue_ignoresInvalidElements() {
        #expect(Set(colorLabelFilterRawValue: "") == Set<PhotoColorLabel>())
        #expect(Set(colorLabelFilterRawValue: "green,bogus") == Set<PhotoColorLabel>([.green]))
    }
}

// MARK: - RatingFilterテスト

struct RatingFilterTests {

    @Test
    func matches_atLeast() {
        let filter = RatingFilter(stars: 3, comparison: .atLeast)
        #expect(filter.matches(3) == true)
        #expect(filter.matches(5) == true)
        #expect(filter.matches(2) == false)
    }

    @Test
    func matches_atMost() {
        let filter = RatingFilter(stars: 3, comparison: .atMost)
        #expect(filter.matches(3) == true)
        #expect(filter.matches(0) == true)
        #expect(filter.matches(4) == false)
    }

    @Test
    func matches_exactly() {
        let filter = RatingFilter(stars: 3, comparison: .exactly)
        #expect(filter.matches(3) == true)
        #expect(filter.matches(2) == false)
        #expect(filter.matches(4) == false)
    }

}

// MARK: - SavedFilterテスト

struct SavedFilterTests {

    @Test
    func matches_savedOnly() {
        #expect(SavedFilter.savedOnly.matches(savedDate: Date()) == true)
        #expect(SavedFilter.savedOnly.matches(savedDate: nil) == false)
    }

    @Test
    func matches_unsavedOnly() {
        #expect(SavedFilter.unsavedOnly.matches(savedDate: nil) == true)
        #expect(SavedFilter.unsavedOnly.matches(savedDate: Date()) == false)
    }

}
