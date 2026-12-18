import Foundation

/// ストア風スクリーンショットの1枚ぶん（シーン）の定義。見出しは英語のみ。
enum ScreenshotSlide: String, CaseIterable {
    case list, filter, rating, exif

    /// 見出しの上に置く小さなラベル
    var eyebrow: String {
        switch self {
        case .list: "BROWSE"
        case .filter: "FILTER"
        case .rating: "SELECT"
        case .exif: "INSPECT"
        }
    }

    var title: String {
        switch self {
        case .list: "Open a folder,\nsee every shot"
        case .filter: "Narrow it down\nin a tap"
        case .rating: "Rate and label\nas you go"
        case .exif: "Check settings\nand fine detail"
        }
    }

    var subtitle: String {
        switch self {
        case .list: "Your JPEGs, grouped by capture date"
        case .filter: "Filter by stars, labels, and more"
        case .rating: "5 stars and 6 color labels"
        case .exif: "Exif info and smooth zoom"
        }
    }

    /// 端末の端に重ねて見せるコールアウトカード
    var callout: (symbol: String, text: String) {
        switch self {
        case .list: ("photo.on.rectangle.angled", "24 photos · 4 days")
        case .filter: ("line.3.horizontal.decrease", "5 of 24 photos")
        case .rating: ("star.fill", "Rated 5 stars")
        case .exif: ("camera.aperture", "f/2.8 · 1/250s · ISO 400")
        }
    }

    /// コールアウトを端末のどちら側へはみ出させるか（交互に置いて単調さを避ける）
    var calloutOnTrailingSide: Bool {
        switch self {
        case .list, .exif: false
        case .filter, .rating: true
        }
    }

    /// コールアウトを端末の下端から何ポイント上に置くか（フィルターはシートを避けて高めに置く）
    var calloutBottomInset: CGFloat {
        switch self {
        case .filter: 430
        case .list, .rating, .exif: 150
        }
    }
}
