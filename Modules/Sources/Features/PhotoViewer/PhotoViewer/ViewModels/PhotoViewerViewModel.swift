import Core
import Observation
import UIKit

@Observable
public final class PhotoViewerViewModel {

    // MARK: - 出力（Observationを通じてViewControllerが読み取る）

    public private(set) var currentIndex: Int
    public private(set) var currentImage: UIImage? = nil
    public private(set) var isLoading: Bool = false
    public private(set) var exifInfo: ExifInfo? = nil
    public private(set) var saveStatus: SaveStatus = .idle
    public private(set) var lastSavedDate: Date? = nil
    public private(set) var currentRating: Int = 0
    public private(set) var currentColorLabel: PhotoColorLabel? = nil
    /// フィルタに適合する写真が1枚も無くなった場合にtrueになる（VCはこれを見てdismissする）
    public private(set) var shouldDismiss: Bool = false
    public var isOverlayVisible: Bool = true
    /// フォトビューア画面のみに適用される画面回転設定
    public private(set) var orientationLock: PhotoViewerOrientationLock

    /// 直近のインデックス変化がスワイプ由来か。スワイプ（`didSwipeTo`）は true、
    /// プログラム遷移（`navigate` 経由のボタン/PiP/フィルタ自動遷移）と初回（`loadInitial`）は false。
    /// VCはこれを見て、スワイプ時は子ページャへの `moveToIndex` を呼ばない（ページャ自身が既に移動済みで、
    /// 呼ぶと高速スワイプ中に非同期遅延したインデックスでページャと綱引きになり引っ掛かるため）。
    public private(set) var lastChangeWasSwipe: Bool = false

    /// レーティング機能が有効か（星ボタン・カラーラベルの表示可否）
    public let isRatingEnabled: Bool

    /// レーティングバー・PiP+回転バーのボタンサイズ（ビューアを開いた時点の設定値）
    public let overlayButtonSize: PhotoViewerOverlayButtonSize

    // MARK: - 派生状態

    /// フィルター済み写真リスト（唯一の真実、SSOT）。FileBrowserが公開し、PhotoViewerがフィルター外れの写真を除去する。
    /// 独自コピーを保持せず、常にphotoCollectionStoreへ委譲する。
    public var allURLs: [URL] { photoCollectionStore.urls }
    public var currentURL: URL { allURLs[currentIndex] }
    public var currentFileName: String { currentURL.lastPathComponent }
    public var canGoPrevious: Bool { currentIndex > 0 }
    public var canGoNext: Bool { currentIndex < allURLs.count - 1 }

    /// PiP再生中に自動的に次の写真へ進める間隔（秒。設定Menuで変更可能）
    public var pipAutoAdvanceIntervalSeconds: Int { settings.pipAutoAdvanceIntervalSeconds }

    // MARK: - 依存関係

    private let imageLoader: any ImageLoaderServiceProtocol
    private let exifService: any ExifServiceProtocol
    private let photoLibrary: any PhotoLibraryServiceProtocol
    private let savedDateStore: any SavedDateStoreProtocol
    private let ratingStore: any PhotoRatingStoreProtocol
    private let colorLabelStore: any ColorLabelStoreProtocol
    private let hapticsService: any HapticsServiceProtocol
    private let settings: any UserDefaultsSettingsStoreProtocol<UserDefaultsSettings>
    /// フィルター済み写真リストの唯一の真実（SSOT）。FileBrowserと共有する
    private let photoCollectionStore: any PhotoCollectionStoreProtocol
    private let ratingFilter: RatingFilter?
    private let colorLabelFilter: Set<PhotoColorLabel>
    private let savedFilter: SavedFilter?

    /// 前後ボタン長押し中の連続ナビゲーション用Task
    private var autoNavigationTask: Task<Void, Never>?
    /// 連続ナビゲーションの実行間隔（秒。設定Menuで変更可能）
    private var autoNavigationIntervalSeconds: Double {
        Double(settings.buttonAutoAdvanceIntervalMilliseconds) / 1000
    }

    // MARK: - 初期化

    public init(input: PhotoViewerInput, dependencies: PhotoViewerDependencies) {
        photoCollectionStore = dependencies.photoCollectionStore
        let urls = photoCollectionStore.urls
        currentIndex = urls.firstIndex(of: input.initialURL) ?? 0
        isRatingEnabled = input.isRatingEnabled
        overlayButtonSize = dependencies.settings.overlayButtonSize
        ratingFilter = input.ratingFilter
        colorLabelFilter = input.colorLabelFilter
        savedFilter = input.savedFilter
        imageLoader = dependencies.imageLoader
        exifService = dependencies.exifService
        photoLibrary = dependencies.photoLibrary
        savedDateStore = dependencies.savedDateStore
        ratingStore = dependencies.ratingStore
        colorLabelStore = dependencies.colorLabelStore
        hapticsService = dependencies.hapticsService
        settings = dependencies.settings
        orientationLock = dependencies.settings.orientationLock
        // urlsが空（想定外）の場合はlastSavedDate/currentRating/currentColorLabelの宣言時デフォルト値のままにする
        if let initialURL = urls.indices.contains(currentIndex) ? urls[currentIndex] : nil {
            lastSavedDate = dependencies.savedDateStore.date(for: initialURL)
            currentRating = dependencies.ratingStore.rating(for: initialURL)
            currentColorLabel = dependencies.colorLabelStore.label(for: initialURL)
        }
    }

    // MARK: - ライフサイクル

    /// 初期インデックスの画像とEXIFを読み込む。VCの準備完了後に一度だけ呼ぶ。
    public func loadInitial() async {
        lastChangeWasSwipe = false
        await loadImageAndExif(for: currentURL)
    }

    // MARK: - ナビゲーション

    public func navigatePrevious() async {
        guard canGoPrevious else { return }
        await navigate(to: currentIndex - 1)
    }

    public func navigateNext() async {
        guard canGoNext else { return }
        await navigate(to: currentIndex + 1)
    }

    /// PiP再生中の自動送り用のナビゲーション。前後ボタンと異なり末尾では停止せず、先頭へ固定でループする
    public func advanceForPictureInPictureAutoPlay() async {
        guard allURLs.count > 1 else { return }
        await navigate(to: (currentIndex + 1) % allURLs.count)
    }

    /// 任意のインデックスへ遷移する（ボタンナビゲーションとレーティング変更による自動遷移で使用）。
    private func navigate(to index: Int) async {
        lastChangeWasSwipe = false
        currentIndex = index
        saveStatus = .idle
        lastSavedDate = savedDateStore.date(for: currentURL)
        currentRating = ratingStore.rating(for: currentURL)
        currentColorLabel = colorLabelStore.label(for: currentURL)
        await loadImageAndExif(for: currentURL)
    }

    /// 写真ページャでのスワイプ完了後に呼ばれる。
    /// 画像はページセルで既に表示済みのため、EXIFのみ読み込む。
    public func didSwipeTo(index: Int, image: UIImage?) async {
        lastChangeWasSwipe = true
        currentIndex = index
        saveStatus = .idle
        currentImage = image
        lastSavedDate = savedDateStore.date(for: currentURL)
        currentRating = ratingStore.rating(for: currentURL)
        currentColorLabel = colorLabelStore.label(for: currentURL)
        await loadExif(for: currentURL)
    }

    /// 前後ボタンの長押しによる連続ナビゲーションを開始する。境界（先頭/末尾）に達すると自動的に停止する。
    public func startAutoNavigation(forward: Bool) {
        stopAutoNavigation()
        autoNavigationTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                if forward {
                    guard canGoNext else { break }
                    await navigateNext()
                } else {
                    guard canGoPrevious else { break }
                    await navigatePrevious()
                }
                guard !Task.isCancelled else { break }
                try? await Task.sleep(for: .seconds(autoNavigationIntervalSeconds))
            }
        }
    }

    /// 連続ナビゲーションを停止する。
    public func stopAutoNavigation() {
        autoNavigationTask?.cancel()
        autoNavigationTask = nil
    }

    // MARK: - レーティング・カラーラベル

    /// 星をタップした時の処理。現在と同じ星の位置なら星0に戻す。
    public func setRating(_ stars: Int) async {
        let newRating = stars == currentRating ? 0 : stars
        currentRating = newRating
        ratingStore.setRating(newRating, for: currentURL)
        await autoNavigateIfFilteredOut()
    }

    /// カラーラベルをタップした時の処理。現在と同じ色ならラベルなしに戻す。
    public func setColorLabel(_ label: PhotoColorLabel) async {
        let newLabel = label == currentColorLabel ? nil : label
        currentColorLabel = newLabel
        colorLabelStore.setLabel(newLabel, for: currentURL)
        await autoNavigateIfFilteredOut()
    }

    /// レーティング・カラーラベル・保存状態のいずれかのフィルタが有効か
    private var hasActiveFilter: Bool {
        ratingFilter != nil || !colorLabelFilter.isEmpty || savedFilter != nil
    }

    /// 指定URLが現在のフィルタ（レーティング・カラーラベル・保存状態の複合条件）に適合するかを返す
    private func matchesFilters(url: URL) -> Bool {
        if let filter = ratingFilter, !filter.matches(ratingStore.rating(for: url)) { return false }
        if !colorLabelFilter.isEmpty {
            guard let label = colorLabelStore.label(for: url), colorLabelFilter.contains(label) else { return false }
        }
        if let savedFilter, !savedFilter.matches(savedDate: savedDateStore.date(for: url)) { return false }
        return true
    }

    /// 現在の写真がフィルタに合わなくなった場合、その写真をphotoCollectionStore（SSOT）から除去する。
    /// store.urlsはもともと全件がフィルタに適合しているため、現在写真を除いた残りは全て適合しており、
    /// 除去後に同じ位置（＝旧next。末尾だったら旧prev）へ遷移すればよい。適合写真が1枚も無くなれば
    /// shouldDismissを立てる。
    private func autoNavigateIfFilteredOut() async {
        guard hasActiveFilter, !matchesFilters(url: currentURL) else { return }
        let removedURL = currentURL
        let removedIndex = currentIndex
        photoCollectionStore.remove(url: removedURL)
        let newCount = allURLs.count
        guard newCount > 0 else {
            shouldDismiss = true
            return
        }
        let newIndex = min(removedIndex, newCount - 1)
        await navigate(to: newIndex)
    }

    // MARK: - 保存

    public func save() async {
        guard currentImage != nil else { return }
        let url = currentURL
        saveStatus = .saving
        do {
            try await photoLibrary.save(fileURL: url)
            let date = Date()
            savedDateStore.setDate(date, for: url)
            lastSavedDate = date
            saveStatus = .success
            hapticsService.notifySuccess()
            await autoNavigateIfFilteredOut()
            try? await Task.sleep(for: .seconds(2))
            // ナビゲーション時は即座に .idle にリセットされるため、まだ .success の場合のみリセット
            if saveStatus == .success {
                saveStatus = .idle
            }
        } catch {
            saveStatus = .failure
            hapticsService.notifyError()
        }
    }

    // MARK: - オーバーレイ

    public func toggleOverlay() {
        isOverlayVisible.toggle()
    }

    // MARK: - 画面回転設定

    /// 画面回転ボタンタップ時の処理。「端末の設定に追従」→「縦画面固定」→「横画面固定」の順に循環する
    public func cycleOrientationLock() {
        orientationLock = orientationLock.next
        settings.orientationLock = orientationLock
    }

    // MARK: - プライベート読み込み

    /// 画像とEXIFを並行して読み込む（ボタンナビゲーションと初回読み込みで使用）。
    private func loadImageAndExif(for url: URL) async {
        isLoading = true
        async let image = imageLoader.loadImage(from: url)
        async let exif = exifService.extractExif(from: url)
        currentImage = await image
        exifInfo = await exif
        isLoading = false
    }

    /// EXIFのみ読み込む（スワイプナビゲーション後に使用。画像は既に表示済み）。
    private func loadExif(for url: URL) async {
        isLoading = true
        exifInfo = await exifService.extractExif(from: url)
        isLoading = false
    }
}
