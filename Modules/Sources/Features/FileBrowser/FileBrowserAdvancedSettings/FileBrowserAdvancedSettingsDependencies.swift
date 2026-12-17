import Core

/// FileBrowserAdvancedSettingsViewController / FileBrowserAdvancedSettingsViewModel が必要とする依存関係をまとめたバンドル。
public struct FileBrowserAdvancedSettingsDependencies {
    public let appIconService: any AppIconServiceProtocol

    public init(appIconService: any AppIconServiceProtocol) {
        self.appIconService = appIconService
    }
}
