import Core
import Foundation
import Observation

// MARK: - FileBrowserAdvancedSettingsViewModel

/// 詳細設定画面専用ViewModel。
/// FileBrowserViewModelとは独立した状態を持ち、変更のたびにonChange系クロージャで呼び出し元へ通知する。
/// 呼び出し元（FileBrowserViewController）がクロージャ内でFileBrowserViewModelへ反映することで、
/// 裏のファイルリストへ変更が伝わる。
/// FileBrowserAdvancedSettingsViewController内でのみ生成されるため、モジュール外には公開しない。
@Observable
final class FileBrowserAdvancedSettingsViewModel {

    /// PiP自動送りの間隔（秒）の選択可能範囲
    static let pipAutoAdvanceIntervalSecondsRange = UserDefaultsSettings.pipAutoAdvanceIntervalSecondsRange
    /// 前後ボタン長押し中の連続ナビゲーション間隔（ミリ秒）の選択可能範囲
    static let buttonAutoAdvanceIntervalMillisecondsRange = UserDefaultsSettings.buttonAutoAdvanceIntervalMillisecondsRange

    var isRatingEnabled: Bool {
        didSet { onRatingEnabledChange(isRatingEnabled) }
    }

    /// 保存時に星をレーティングとして付与するか（iOS 27以降）
    var isRatingOnSaveEnabled: Bool {
        didSet { onRatingOnSaveEnabledChange(isRatingOnSaveEnabled) }
    }

    var pipAutoAdvanceIntervalSeconds: Int {
        didSet { onPipAutoAdvanceIntervalSecondsChange(pipAutoAdvanceIntervalSeconds) }
    }

    var buttonAutoAdvanceIntervalMilliseconds: Int {
        didSet { onButtonAutoAdvanceIntervalMillisecondsChange(buttonAutoAdvanceIntervalMilliseconds) }
    }

    var overlayButtonSize: PhotoViewerOverlayButtonSize {
        didSet { onOverlayButtonSizeChange(overlayButtonSize) }
    }

    /// 現在のアプリアイコンの色。変更はOSの確認アラートを経て成功した場合のみ反映する。
    private(set) var appIconColor: AppIconColor

    private let appIconService: any AppIconServiceProtocol
    private let onRatingEnabledChange: (Bool) -> Void
    private let onRatingOnSaveEnabledChange: (Bool) -> Void
    private let onPipAutoAdvanceIntervalSecondsChange: (Int) -> Void
    private let onButtonAutoAdvanceIntervalMillisecondsChange: (Int) -> Void
    private let onOverlayButtonSizeChange: (PhotoViewerOverlayButtonSize) -> Void
    private let onClearCacheRequested: () -> (isRatingEnabled: Bool, isRatingOnSaveEnabled: Bool, pipAutoAdvanceIntervalSeconds: Int, buttonAutoAdvanceIntervalMilliseconds: Int, overlayButtonSize: PhotoViewerOverlayButtonSize)

    init(
        dependencies: FileBrowserAdvancedSettingsDependencies,
        isRatingEnabled: Bool,
        isRatingOnSaveEnabled: Bool,
        pipAutoAdvanceIntervalSeconds: Int,
        buttonAutoAdvanceIntervalMilliseconds: Int,
        overlayButtonSize: PhotoViewerOverlayButtonSize,
        onRatingEnabledChange: @escaping (Bool) -> Void,
        onRatingOnSaveEnabledChange: @escaping (Bool) -> Void,
        onPipAutoAdvanceIntervalSecondsChange: @escaping (Int) -> Void,
        onButtonAutoAdvanceIntervalMillisecondsChange: @escaping (Int) -> Void,
        onOverlayButtonSizeChange: @escaping (PhotoViewerOverlayButtonSize) -> Void,
        onClearCacheRequested: @escaping () -> (isRatingEnabled: Bool, isRatingOnSaveEnabled: Bool, pipAutoAdvanceIntervalSeconds: Int, buttonAutoAdvanceIntervalMilliseconds: Int, overlayButtonSize: PhotoViewerOverlayButtonSize)
    ) {
        self.appIconService = dependencies.appIconService
        self.appIconColor = dependencies.appIconService.currentColor
        self.isRatingEnabled = isRatingEnabled
        self.isRatingOnSaveEnabled = isRatingOnSaveEnabled
        self.pipAutoAdvanceIntervalSeconds = pipAutoAdvanceIntervalSeconds
        self.buttonAutoAdvanceIntervalMilliseconds = buttonAutoAdvanceIntervalMilliseconds
        self.overlayButtonSize = overlayButtonSize
        self.onRatingEnabledChange = onRatingEnabledChange
        self.onRatingOnSaveEnabledChange = onRatingOnSaveEnabledChange
        self.onPipAutoAdvanceIntervalSecondsChange = onPipAutoAdvanceIntervalSecondsChange
        self.onButtonAutoAdvanceIntervalMillisecondsChange = onButtonAutoAdvanceIntervalMillisecondsChange
        self.onOverlayButtonSizeChange = onOverlayButtonSizeChange
        self.onClearCacheRequested = onClearCacheRequested
    }

    /// アプリアイコンの色を変更する。失敗した場合は選択を変えない。
    func selectAppIconColor(_ color: AppIconColor) async {
        guard color != appIconColor else { return }
        do {
            try await appIconService.setColor(color)
            appIconColor = color
        } catch {
            appIconColor = appIconService.currentColor
        }
    }

    /// キャッシュを消去し、リセット後の値をこのViewModelへも反映する
    func clearCache() {
        let defaults = onClearCacheRequested()
        isRatingEnabled = defaults.isRatingEnabled
        isRatingOnSaveEnabled = defaults.isRatingOnSaveEnabled
        pipAutoAdvanceIntervalSeconds = defaults.pipAutoAdvanceIntervalSeconds
        buttonAutoAdvanceIntervalMilliseconds = defaults.buttonAutoAdvanceIntervalMilliseconds
        overlayButtonSize = defaults.overlayButtonSize
    }
}
