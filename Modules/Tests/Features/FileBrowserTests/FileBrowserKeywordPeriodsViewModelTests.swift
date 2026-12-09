import Core
import Foundation
import MocksForTest
import Testing
@testable import FileBrowser

struct FileBrowserKeywordPeriodsViewModelTests {

    private let store = MockKeywordPeriodStore()
    private let base = Date(timeIntervalSince1970: 1_000_020)  // 1_000_000秒台の分の途中（秒が0でない）

    private func makeViewModel() -> FileBrowserKeywordPeriodsViewModel {
        FileBrowserKeywordPeriodsViewModel(store: store)
    }

    @Test
    func init_loadsExistingPeriods() {
        store.save(KeywordPeriod(name: "旅行", start: base, end: base.addingTimeInterval(3600)))

        #expect(makeViewModel().periods.map(\.name) == ["旅行"])
    }

    @Test
    func makeNewPeriod_startsAtCurrentMinute_andLastsOneHour() {
        let period = makeViewModel().makeNewPeriod(now: base)

        #expect(period.name.isEmpty)
        #expect(period.start.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 60) == 0)
        #expect(period.end.timeIntervalSince(period.start) == 3600)
    }

    @Test
    func isValid_requiresNonBlankName_andEndNotBeforeStart() {
        let viewModel = makeViewModel()

        #expect(viewModel.isValid(KeywordPeriod(name: "旅行", start: base, end: base.addingTimeInterval(60))))
        #expect(!viewModel.isValid(KeywordPeriod(name: "  ", start: base, end: base.addingTimeInterval(60))))
        #expect(!viewModel.isValid(KeywordPeriod(name: "旅行", start: base.addingTimeInterval(600), end: base)))
    }

    @Test
    func save_addsPeriod_andRefreshesList() {
        let viewModel = makeViewModel()

        viewModel.save(KeywordPeriod(name: " 旅行 ", start: base, end: base.addingTimeInterval(3600)))

        #expect(viewModel.periods.map(\.name) == ["旅行"])
        #expect(store.periods.count == 1)
    }

    @Test
    func save_normalizesStartToMinuteStart_andEndToMinuteEnd() throws {
        let viewModel = makeViewModel()

        viewModel.save(KeywordPeriod(name: "A", start: base, end: base))

        let saved = try #require(viewModel.periods.first)
        #expect(saved.start.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 60) == 0)
        // 終了はその分の59秒まで含める
        #expect(saved.end.timeIntervalSince(saved.start) == 59)
    }

    @Test
    func save_ignoresInvalidPeriod() {
        let viewModel = makeViewModel()

        viewModel.save(KeywordPeriod(name: "", start: base, end: base.addingTimeInterval(60)))

        #expect(viewModel.periods.isEmpty)
        #expect(store.periods.isEmpty)
    }

    @Test
    func save_updatesExistingPeriod_withSameID() {
        let viewModel = makeViewModel()
        var period = KeywordPeriod(name: "旧", start: base, end: base.addingTimeInterval(3600))
        viewModel.save(period)

        period.name = "新"
        viewModel.save(period)

        #expect(viewModel.periods.map(\.name) == ["新"])
    }

    @Test
    func delete_byID_removesPeriod() {
        let viewModel = makeViewModel()
        viewModel.save(KeywordPeriod(name: "A", start: base, end: base.addingTimeInterval(3600)))
        let id = viewModel.periods[0].id

        viewModel.delete(id: id)

        #expect(viewModel.periods.isEmpty)
    }

    @Test
    func delete_atOffsets_removesSelectedPeriods() {
        let viewModel = makeViewModel()
        viewModel.save(KeywordPeriod(name: "A", start: base, end: base.addingTimeInterval(3600)))
        viewModel.save(KeywordPeriod(name: "B", start: base.addingTimeInterval(7200), end: base.addingTimeInterval(10800)))

        viewModel.delete(at: IndexSet(integer: 0))

        #expect(viewModel.periods.map(\.name) == ["B"])
    }
}
