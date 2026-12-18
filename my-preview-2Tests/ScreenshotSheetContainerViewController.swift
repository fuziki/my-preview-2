import UIKit

/// 背景の画面の上に、シート風に別の画面を重ねるコンテナ。
/// 実際のハーフモーダルは端末枠の外（ウィンドウ全体）へ表示されてしまうため、
/// 端末枠の中へ収めたい撮影用に、子ViewControllerとして下部へ重ねて見た目だけを再現する。
final class ScreenshotSheetContainerViewController: UIViewController {

    private let background: UIViewController
    private let sheet: UIViewController
    private let sheetContainer = UIView()

    /// シートと画面端の余白（iOS 26 のハーフモーダルは端から浮いて表示される）
    private let inset: CGFloat = 8
    private let cornerRadius: CGFloat = 34

    init(background: UIViewController, sheet: UIViewController) {
        self.background = background
        self.sheet = sheet
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        addChild(background)
        background.view.frame = view.bounds
        background.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(background.view)
        background.didMove(toParent: self)

        // 背景が透けると薄いラベルが読めなくなるため、不透明な背景にする。影はクリップしないコンテナ側に付け、
        // 角丸のクリップは中身（シートの view）側で行う
        sheetContainer.backgroundColor = .systemBackground
        sheetContainer.layer.cornerRadius = cornerRadius
        sheetContainer.layer.cornerCurve = .continuous
        sheetContainer.layer.shadowColor = UIColor.black.cgColor
        sheetContainer.layer.shadowOpacity = 0.25
        sheetContainer.layer.shadowRadius = 16
        sheetContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.addSubview(sheetContainer)

        addChild(sheet)
        sheet.view.frame = sheetContainer.bounds
        sheet.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        sheet.view.layer.cornerRadius = cornerRadius
        sheet.view.layer.cornerCurve = .continuous
        sheet.view.clipsToBounds = true
        sheetContainer.addSubview(sheet.view)
        sheet.didMove(toParent: self)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let width = view.bounds.width - inset * 2
        let fitting = sheet.view.systemLayoutSizeFitting(
            CGSize(width: width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        let height = fitting.height
        sheetContainer.frame = CGRect(
            x: inset,
            y: view.bounds.height - inset - height,
            width: width,
            height: height
        )
    }
}
