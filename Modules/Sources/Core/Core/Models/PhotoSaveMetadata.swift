import Foundation

/// 写真を写真ライブラリへ保存するときに付与するメタデータ（iOS 27以降で反映される）
public struct PhotoSaveMetadata: Equatable {
    /// 星の数（1〜5）。0は未設定で、付与しない
    public var rating: Int
    /// キーワード（期間名）。空なら付与しない
    public var keywords: [String]

    public init(rating: Int = 0, keywords: [String] = []) {
        self.rating = rating
        self.keywords = keywords
    }

    public static let empty = PhotoSaveMetadata()
}
