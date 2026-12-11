import Core
import Foundation

public struct FileBrowserSection: Sendable {
    public nonisolated struct ID: Hashable, Sendable {
        /// 撮影日のキー（yyyy-MM-dd）
        public let dateKey: String
        /// 撮影日時が属する期間の名前（該当なしは空）。期間の組み合わせが変わる位置でセクションを区切る
        public let periodNames: [String]
        /// 同じ日付・同じ期間の組み合わせが、並びの途中で別のセクションを挟んで再び現れた場合の連番。
        /// セクション名が同一でもIDは一意にするために使う
        public let occurrence: Int

        public init(dateKey: String, periodNames: [String] = [], occurrence: Int = 0) {
            self.dateKey = dateKey
            self.periodNames = periodNames
            self.occurrence = occurrence
        }
    }
    public let id: ID
    public let items: [FileItem]
}
