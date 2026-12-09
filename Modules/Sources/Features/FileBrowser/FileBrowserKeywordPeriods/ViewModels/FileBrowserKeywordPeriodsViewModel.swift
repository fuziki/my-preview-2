import Core
import Foundation
import Observation

// MARK: - FileBrowserKeywordPeriodsViewModel

/// キーワード期間の一覧・編集画面専用ViewModel。
/// 期間はKeywordPeriodStoreが唯一の保存先で、保存時のキーワード付与（PhotoLibraryService）も同じストアを読むため、
/// 画面内の追加・編集・削除はそのままストアへ反映すれば呼び出し元への通知は不要。
/// FileBrowserKeywordPeriodsViewController内でのみ生成されるため、モジュール外には公開しない。
@Observable
final class FileBrowserKeywordPeriodsViewModel {

    private(set) var periods: [KeywordPeriod]

    private let store: any KeywordPeriodStoreProtocol

    init(store: any KeywordPeriodStoreProtocol) {
        self.store = store
        self.periods = store.allPeriods()
    }

    /// 新規追加用の下書き。現在時刻（分単位）から1時間の期間にする
    func makeNewPeriod(now: Date = Date()) -> KeywordPeriod {
        let start = Self.floorToMinute(now)
        return KeywordPeriod(name: "", start: start, end: start.addingTimeInterval(60 * 60))
    }

    /// 期間として保存できるか。名前が空でなく、終了が開始以降であること
    func isValid(_ period: KeywordPeriod) -> Bool {
        !period.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && Self.floorToMinute(period.start) <= Self.floorToMinute(period.end)
    }

    /// 期間を追加または更新する。不正な期間（isValidがfalse）は保存しない。
    /// 日時は「分」単位で指定する仕様のため、開始はその分の0秒、終了はその分の59秒に正規化し、
    /// 終了に指定した分の撮影写真まで期間に含める。
    func save(_ period: KeywordPeriod) {
        guard isValid(period) else { return }
        var normalized = period
        normalized.name = period.name.trimmingCharacters(in: .whitespacesAndNewlines)
        normalized.start = Self.floorToMinute(period.start)
        normalized.end = Self.floorToMinute(period.end).addingTimeInterval(59)
        store.save(normalized)
        periods = store.allPeriods()
    }

    func delete(id: UUID) {
        store.delete(id: id)
        periods = store.allPeriods()
    }

    /// 一覧のスワイプ削除用
    func delete(at offsets: IndexSet) {
        for index in offsets {
            store.delete(id: periods[index].id)
        }
        periods = store.allPeriods()
    }

    private static func floorToMinute(_ date: Date) -> Date {
        Date(timeIntervalSinceReferenceDate: (date.timeIntervalSinceReferenceDate / 60).rounded(.down) * 60)
    }
}
