import Foundation

// MARK: - AppIconColor

/// アプリアイコンの色。赤が標準アイコン（AppIcon）で、それ以外は代替アイコン（AppIcon-<色>）。
public enum AppIconColor: CaseIterable {
    case red
    case green
    case yellow
    case blue
    case pink

    /// `UIApplication.setAlternateIconName(_:)` に渡す代替アイコン名。標準アイコン（赤）は `nil`。
    public var alternateIconName: String? {
        switch self {
        case .red: nil
        case .green: "AppIcon-Green"
        case .yellow: "AppIcon-Yellow"
        case .blue: "AppIcon-Blue"
        case .pink: "AppIcon-Pink"
        }
    }

    /// `UIApplication.alternateIconName` から復元する。標準アイコン（`nil`）や未知の名前は赤にする。
    public init(alternateIconName: String?) {
        self = Self.allCases.first { $0.alternateIconName == alternateIconName } ?? .red
    }
}
