import Core
import Localization
import SwiftUI
import UIKit

// MARK: - FileBrowserKeywordPeriodsViewController

/// キーワード期間の一覧・編集画面を表すView Controller。ファイルブラウザのカレンダーボタンからpushで表示される。
/// FileBrowserKeywordPeriodsViewModelの生成をこの中にカプセル化し、呼び出し側（AppScreenProvider）は
/// ストアだけを意識すればよい構造にする。
public final class FileBrowserKeywordPeriodsViewController: UIHostingController<FileBrowserKeywordPeriodsView> {

    public init(keywordPeriodStore: any KeywordPeriodStoreProtocol) {
        let viewModel = FileBrowserKeywordPeriodsViewModel(store: keywordPeriodStore)
        super.init(rootView: FileBrowserKeywordPeriodsView(viewModel: viewModel))
        title = L10n.FileBrowser.KeywordPeriods.title
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
