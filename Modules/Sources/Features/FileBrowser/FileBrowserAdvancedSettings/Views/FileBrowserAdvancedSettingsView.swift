import Core
import Localization
import SwiftUI

// MARK: - FileBrowserAdvancedSettingsView

/// 設定メニューの「詳細設定」からpushで表示する詳細設定画面。
/// レーティング機能のオンオフ・保存時のレーティング付与（iOS 27以降）・PiP自動送り間隔・長押し連続送り間隔・オーバーレイボタンサイズ・アプリアイコンの色・キャッシュ消去をひとつの画面にまとめる。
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
                HStack {
                    ForEach(AppIconColor.allCases, id: \.self) { color in
                        Spacer(minLength: 0)
                        AppIconColorSwatch(color: color, isSelected: viewModel.appIconColor == color) {
                            Task { await viewModel.selectAppIconColor(color) }
                        }
                        Spacer(minLength: 0)
                    }
                }
            } header: {
                Text(L10n.FileBrowser.appIcon)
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

// MARK: - AppIconColorSwatch

/// アプリアイコンの色を選ぶ円形のスウォッチ。選択中はチェックマークを重ねる。
private struct AppIconColorSwatch: View {
    let color: AppIconColor
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(LinearGradient(colors: color.gradientColors, startPoint: .top, endPoint: .bottom))
                .frame(width: 44, height: 44)
                .overlay {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(color.displayName)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - AppIconColor + 表示

private extension AppIconColor {
    /// スウォッチ用のグラデーション（アイコンの標準外観の背景色に合わせる）
    var gradientColors: [Color] {
        switch self {
        case .red: [Color(hex: 0xFF7066), Color(hex: 0xE42A22)]
        case .green: [Color(hex: 0x5EDB7A), Color(hex: 0x1C9E45)]
        case .yellow: [Color(hex: 0xFFDD4F), Color(hex: 0xF5A900)]
        case .blue: [Color(hex: 0x4DA8FF), Color(hex: 0x1763E6)]
        case .pink: [Color(hex: 0xFF86C3), Color(hex: 0xF23D92)]
        }
    }

    var displayName: String {
        switch self {
        case .red: L10n.FileBrowser.appIconRed
        case .green: L10n.FileBrowser.appIconGreen
        case .yellow: L10n.FileBrowser.appIconYellow
        case .blue: L10n.FileBrowser.appIconBlue
        case .pink: L10n.FileBrowser.appIconPink
        }
    }
}

private extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
