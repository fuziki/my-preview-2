import Foundation

// MARK: - KeywordPeriod

/// 写真保存時にキーワードとして付与する期間。
/// 期間名がそのままキーワードになり、撮影日時が開始〜終了（両端を含む）に入る写真へ付与される。
/// 複数の期間は互いに重複してよい。
public struct KeywordPeriod: Identifiable, Equatable {
    public var id: UUID
    /// 期間名（キーワードとして保存される）
    public var name: String
    public var start: Date
    public var end: Date

    public init(id: UUID = UUID(), name: String, start: Date, end: Date) {
        self.id = id
        self.name = name
        self.start = start
        self.end = end
    }

    /// 指定の日時が期間内（開始・終了を含む）かどうか
    public func contains(_ date: Date) -> Bool {
        start <= date && date <= end
    }
}

extension Sequence<KeywordPeriod> {
    /// 指定の日時を含む期間の名前をキーワードとして返す。
    /// 前後の空白を除いた空の名前は除外し、同名の期間が重複しても1つにまとめる。順序は元の並びを保つ。
    public func keywords(at date: Date) -> [String] {
        var result: [String] = []
        for period in self where period.contains(date) {
            let name = period.name.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty, !result.contains(name) {
                result.append(name)
            }
        }
        return result
    }
}
