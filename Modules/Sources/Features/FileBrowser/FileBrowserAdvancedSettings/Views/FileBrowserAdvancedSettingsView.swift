import Core
import Localization
import SwiftUI

// MARK: - FileBrowserAdvancedSettingsView

/// 設定メニューの「詳細設定」からpushで表示する詳細設定画面。
/// レーティング機能のオンオフ・保存時のレーティング付与（iOS 27以降）・PiP自動送り間隔・長押し連続送り間隔・オーバーレイボタンサイズ・キャッシュ消去をひとつの画面にまとめる。
public struct FileBrowserAdvancedSettingsView: View {

    // FileBrowserAdvancedSettingsViewControllerから渡された値をこのViewが保持する。
    // 参照型（@Observable）なので@Stateで保持してもプロパティの変更はそのままonChange系クロージャへ伝播する。
    @State private var viewModel: FileBrowserAdvancedSettingsViewModel
    @State private var isShowingClearCacheConfirmation = false

    init(viewModel: FileBrowserAdvancedSettingsViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        Form {
            Section {
                Toggle(L10n.FileBrowser.ratingFeature, isOn: $viewModel.isRatingEnabled)
            }

            // 保存時のレーティング・キーワード付与はiOS 27以降のPhotoKitでのみ反映されるため、それ未満では表示しない
            if #available(iOS 27.0, *) {
                Section {
                    Toggle(L10n.FileBrowser.ratingOnSave, isOn: $viewModel.isRatingOnSaveEnabled)
                } footer: {
                    Text(L10n.FileBrowser.ratingOnSaveFooter)
                }
            }

            Section {
                Stepper(
                    L10n.FileBrowser.pipAutoAdvanceIntervalValue(viewModel.pipAutoAdvanceIntervalSeconds),
                    value: $viewModel.pipAutoAdvanceIntervalSeconds,
                    in: FileBrowserAdvancedSettingsViewModel.pipAutoAdvanceIntervalSecondsRange
                )
            } header: {
                Text(L10n.FileBrowser.pipAutoAdvanceInterval)
            }

            Section {
                Stepper(
                    L10n.FileBrowser.buttonAutoAdvanceIntervalValue(viewModel.buttonAutoAdvanceIntervalMilliseconds),
                    value: $viewModel.buttonAutoAdvanceIntervalMilliseconds,
                    in: FileBrowserAdvancedSettingsViewModel.buttonAutoAdvanceIntervalMillisecondsRange,
                    step: 10
                )
            } header: {
                Text(L10n.FileBrowser.buttonAutoAdvanceInterval)
            }

            Section {
                Picker(L10n.FileBrowser.overlayButtonSize, selection: $viewModel.overlayButtonSize) {
                    ForEach(PhotoViewerOverlayButtonSize.allCases, id: \.self) { size in
                        Text(size.displayName).tag(size)
                    }
                }
                .pickerStyle(.segmented)
            } header: {
                Text(L10n.FileBrowser.overlayButtonSize)
            } footer: {
                Text(L10n.FileBrowser.overlayButtonSizeFooter)
            }

            Section {
                Button(L10n.FileBrowser.clearCache, role: .destructive) {
                    isShowingClearCacheConfirmation = true
                }
            }
        }
        .alert(
            L10n.FileBrowser.clearCache,
            isPresented: $isShowingClearCacheConfirmation
        ) {
            Button(L10n.Common.cancel, role: .cancel) {}
            Button(L10n.Common.clear, role: .destructive) {
                viewModel.clearCache()
            }
        } message: {
            Text(L10n.FileBrowser.clearCacheAlertMessage)
        }
    }
}

// MARK: - PhotoViewerOverlayButtonSize + 表示名

private extension PhotoViewerOverlayButtonSize {
    var displayName: String {
        switch self {
        case .small: L10n.FileBrowser.overlayButtonSizeSmall
        case .medium: L10n.FileBrowser.overlayButtonSizeMedium
        case .large: L10n.FileBrowser.overlayButtonSizeLarge
        }
    }
}
