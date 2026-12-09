import Foundation
import Testing
@testable import Core

struct KeywordPeriodTests {

    private let base = Date(timeIntervalSince1970: 1_000_000)

    private func period(_ name: String, from startOffset: TimeInterval, to endOffset: TimeInterval) -> KeywordPeriod {
        KeywordPeriod(name: name, start: base.addingTimeInterval(startOffset), end: base.addingTimeInterval(endOffset))
    }

    @Test
    func contains_includesBothEnds() {
        let period = period("A", from: 0, to: 100)

        #expect(period.contains(base))
        #expect(period.contains(base.addingTimeInterval(100)))
        #expect(!period.contains(base.addingTimeInterval(-1)))
        #expect(!period.contains(base.addingTimeInterval(101)))
    }

    @Test
    func keywords_returnsNamesOfAllMatchingPeriods_inOriginalOrder() {
        let periods = [period("A", from: 0, to: 100), period("B", from: 50, to: 150), period("C", from: 200, to: 300)]

        #expect(periods.keywords(at: base.addingTimeInterval(60)) == ["A", "B"])
    }

    @Test
    func keywords_removesDuplicateNames() {
        let periods = [period("旅行", from: 0, to: 100), period("旅行", from: 50, to: 150)]

        #expect(periods.keywords(at: base.addingTimeInterval(60)) == ["旅行"])
    }

    @Test
    func keywords_excludesBlankNames_andTrimsWhitespace() {
        let periods = [period("  ", from: 0, to: 100), period(" 旅行 ", from: 0, to: 100)]

        #expect(periods.keywords(at: base.addingTimeInterval(10)) == ["旅行"])
    }

    @Test
    func keywords_isEmpty_whenNoPeriodMatches() {
        let periods = [period("A", from: 0, to: 100)]

        #expect(periods.keywords(at: base.addingTimeInterval(500)).isEmpty)
    }
}
