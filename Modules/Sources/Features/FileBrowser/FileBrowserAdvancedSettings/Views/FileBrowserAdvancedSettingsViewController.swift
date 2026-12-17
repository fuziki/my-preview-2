import Core
import Localization
import SwiftUI
import UIKit

// MARK: - FileBrowserAdvancedSettingsViewController

/// 詳細設定画面を表すView Controller。設定メニューの「詳細設定」からpushで表示される。
/// FileBrowserAdvancedSettingsViewModelの生成をこの中にカプセル化し、呼び出し側（AppContainer）は
/// 現在値と各種変更クロージャのみを意識すればよい構造にする。
public final class FileBrowserAdvancedSettingsViewController: UIHostingController<FileBrowserAdvancedSettingsView> {

    public init(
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
        let viewModel = FileBrowserAdvancedSettingsViewModel(
            dependencies: dependencies,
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
        super.init(rootView: FileBrowserAdvancedSettingsView(viewModel: viewModel))
        title = L10n.FileBrowser.advancedSettings
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
