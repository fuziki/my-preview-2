import Foundation
import SwiftData
import Testing
@testable import Core

struct KeywordPeriodStoreTests {

    private func makeStore() -> KeywordPeriodStore {
        let schema = Schema([KeywordPeriodRecord.self])
        let container = try! ModelContainer(
            for: schema,
            configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)]
        )
        return KeywordPeriodStore(modelContainer: container)
    }

    private let base = Date(timeIntervalSince1970: 1_000_000)

    @Test
    func allPeriods_isEmpty_initially() {
        #expect(makeStore().allPeriods().isEmpty)
    }

    @Test
    func save_addsPeriod_sortedByStart() {
        let store = makeStore()
        let later = KeywordPeriod(name: "later", start: base.addingTimeInterval(100), end: base.addingTimeInterval(200))
        let earlier = KeywordPeriod(name: "earlier", start: base, end: base.addingTimeInterval(50))

        store.save(later)
        store.save(earlier)

        #expect(store.allPeriods().map(\.name) == ["earlier", "later"])
    }

    @Test
    func save_updatesExistingPeriod_withSameID() {
        let store = makeStore()
        var period = KeywordPeriod(name: "old", start: base, end: base.addingTimeInterval(50))
        store.save(period)

        period.name = "new"
        period.end = base.addingTimeInterval(500)
        store.save(period)

        #expect(store.allPeriods() == [period])
    }

    @Test
    func delete_removesOnlyTargetPeriod() {
        let store = makeStore()
        let a = KeywordPeriod(name: "a", start: base, end: base.addingTimeInterval(50))
        let b = KeywordPeriod(name: "b", start: base.addingTimeInterval(100), end: base.addingTimeInterval(150))
        store.save(a)
        store.save(b)

        store.delete(id: a.id)

        #expect(store.allPeriods() == [b])
    }
}
