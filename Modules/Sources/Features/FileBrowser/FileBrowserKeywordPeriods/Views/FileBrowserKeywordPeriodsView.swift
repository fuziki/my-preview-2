import Core
import Localization
import SwiftUI

// MARK: - FileBrowserKeywordPeriodsView

/// キーワード期間の一覧画面。タップで編集、右上の＋で追加、スワイプで削除する。
/// 追加・編集はシートで行う。
public struct FileBrowserKeywordPeriodsView: View {

    @State private var viewModel: FileBrowserKeywordPeriodsViewModel
    /// 編集中の期間（nilなら非表示）。新規追加時は新しいidの下書きが入る
    @State private var editingPeriod: KeywordPeriod?

    init(viewModel: FileBrowserKeywordPeriodsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    public var body: some View {
        List {
            Section {
                ForEach(viewModel.periods) { period in
                    Button {
                        editingPeriod = period
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(period.name)
                                .foregroundStyle(.primary)
                            Text(rangeText(for: period))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { viewModel.delete(at: $0) }
            } footer: {
                Text(L10n.FileBrowser.KeywordPeriods.footer)
            }
        }
        .overlay {
            if viewModel.periods.isEmpty {
                ContentUnavailableView(
                    L10n.FileBrowser.KeywordPeriods.empty,
                    systemImage: "calendar",
                    description: Text(L10n.FileBrowser.KeywordPeriods.emptyDescription)
                )
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(L10n.FileBrowser.KeywordPeriods.add, systemImage: "plus") {
                    editingPeriod = viewModel.makeNewPeriod()
                }
            }
        }
        .sheet(item: $editingPeriod) { period in
            FileBrowserKeywordPeriodEditView(
                period: period,
                isNew: !viewModel.periods.contains { $0.id == period.id },
                isValid: { viewModel.isValid($0) },
                onSave: { viewModel.save($0) }
            )
        }
    }

    private func rangeText(for period: KeywordPeriod) -> String {
        let format = Date.FormatStyle(date: .abbreviated, time: .shortened)
        return "\(period.start.formatted(format)) – \(period.end.formatted(format))"
    }
}

// MARK: - FileBrowserKeywordPeriodEditView

/// 期間1件の追加・編集シート。期間名（キーワード）と開始・終了の年月日時分を入力する
struct FileBrowserKeywordPeriodEditView: View {

    @Environment(\.dismiss) private var dismiss
    @State private var draft: KeywordPeriod

    private let isNew: Bool
    private let isValid: (KeywordPeriod) -> Bool
    private let onSave: (KeywordPeriod) -> Void

    init(
        period: KeywordPeriod,
        isNew: Bool,
        isValid: @escaping (KeywordPeriod) -> Bool,
        onSave: @escaping (KeywordPeriod) -> Void
    ) {
        _draft = State(initialValue: period)
        self.isNew = isNew
        self.isValid = isValid
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(L10n.FileBrowser.KeywordPeriods.name, text: $draft.name)
                }
                Section {
                    DatePicker(
                        L10n.FileBrowser.KeywordPeriods.start,
                        selection: $draft.start,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    DatePicker(
                        L10n.FileBrowser.KeywordPeriods.end,
                        selection: $draft.end,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                } footer: {
                    if draft.end < draft.start {
                        Text(L10n.FileBrowser.KeywordPeriods.invalidRange)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(isNew ? L10n.FileBrowser.KeywordPeriods.add : L10n.FileBrowser.KeywordPeriods.edit)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.Common.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.Common.save) {
                        onSave(draft)
                        dismiss()
                    }
                    .disabled(!isValid(draft))
                }
            }
        }
    }
}
