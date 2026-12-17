import UIKit

// MARK: - AppIconServiceProtocol

/// アプリアイコンの色を読み書きするサービス。選択中の色はOSが保持するため、アプリ側では永続化しない。
public protocol AppIconServiceProtocol {
    /// 現在設定されているアイコンの色
    var currentColor: AppIconColor { get }

    /// アイコンを変更する。OSが変更確認のアラートを表示する。
    func setColor(_ color: AppIconColor) async throws
}

// MARK: - AppIconService

public final class AppIconService: AppIconServiceProtocol {
    public init() {}

    public var currentColor: AppIconColor {
        AppIconColor(alternateIconName: UIApplication.shared.alternateIconName)
    }

    public func setColor(_ color: AppIconColor) async throws {
        try await UIApplication.shared.setAlternateIconName(color.alternateIconName)
    }
}
