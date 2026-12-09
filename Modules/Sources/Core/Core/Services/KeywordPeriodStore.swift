import Foundation
import SwiftData

/// 保存時にキーワードを付与する期間を保持する。
public protocol KeywordPeriodStoreProtocol {
    /// 開始日時の昇順で全期間を返す
    func allPeriods() -> [KeywordPeriod]
    /// 同じidの期間があれば更新し、無ければ追加する
    func save(_ period: KeywordPeriod)
    func delete(id: UUID)
}

/// 期間の永続化レコード。SwiftDataで管理する
@Model
public final class KeywordPeriodRecord {
    public var id: UUID
    public var name: String
    public var start: Date
    public var end: Date

    public init(id: UUID, name: String, start: Date, end: Date) {
        self.id = id
        self.name = name
        self.start = start
        self.end = end
    }
}

public final class KeywordPeriodStore: KeywordPeriodStoreProtocol {
    private let modelContext: ModelContext

    public init(modelContainer: ModelContainer) {
        modelContext = ModelContext(modelContainer)
    }

    /// 本番用のModelContainerを生成する。永続化ストアの初期化に失敗した場合はインメモリで動作を継続する
    public static func makeDefaultModelContainer() -> ModelContainer {
        let schema = Schema([KeywordPeriodRecord.self])
        do {
            // 他のストアの既定ストアファイルと衝突しないよう名前付きストアに保存する
            return try ModelContainer(
                for: schema,
                configurations: [ModelConfiguration("KeywordPeriod", schema: schema)]
            )
        } catch {
            return try! ModelContainer(
                for: schema,
                configurations: [ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)]
            )
        }
    }

    public func allPeriods() -> [KeywordPeriod] {
        let descriptor = FetchDescriptor<KeywordPeriodRecord>(sortBy: [SortDescriptor(\.start)])
        let records = (try? modelContext.fetch(descriptor)) ?? []
        return records.map { KeywordPeriod(id: $0.id, name: $0.name, start: $0.start, end: $0.end) }
    }

    public func save(_ period: KeywordPeriod) {
        if let existing = record(for: period.id) {
            existing.name = period.name
            existing.start = period.start
            existing.end = period.end
        } else {
            modelContext.insert(KeywordPeriodRecord(id: period.id, name: period.name, start: period.start, end: period.end))
        }
        try? modelContext.save()
    }

    public func delete(id: UUID) {
        if let existing = record(for: id) {
            modelContext.delete(existing)
            try? modelContext.save()
        }
    }

    private func record(for id: UUID) -> KeywordPeriodRecord? {
        let descriptor = FetchDescriptor<KeywordPeriodRecord>(predicate: #Predicate { $0.id == id })
        return try? modelContext.fetch(descriptor).first
    }
}
