import Core
import Foundation

/// KeywordPeriodStoreProtocolのテスト用モック（インメモリ）
public final class MockKeywordPeriodStore: KeywordPeriodStoreProtocol {
    public var periods: [KeywordPeriod] = []

    public init() {}

    public func allPeriods() -> [KeywordPeriod] {
        periods.sorted { $0.start < $1.start }
    }

    public func save(_ period: KeywordPeriod) {
        if let index = periods.firstIndex(where: { $0.id == period.id }) {
            periods[index] = period
        } else {
            periods.append(period)
        }
    }

    public func delete(id: UUID) {
        periods.removeAll { $0.id == id }
    }
}
