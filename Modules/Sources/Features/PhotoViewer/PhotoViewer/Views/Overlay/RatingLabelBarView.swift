import UIKit
import Core

/// glass effect のカプセル形座布団の上に、レーティングの星1〜5とカラーラベル6色を
/// 横並びで載せる入力ビュー。
public final class RatingLabelBarView: UIView {

    /// 星がタップされた時に呼ばれる（引数はタップされた星の位置 1〜5）
    public var onStarTapped: ((Int) -> Void)?

    /// カラーラベルがタップされた時に呼ばれる
    public var onColorTapped: ((PhotoColorLabel) -> Void)?

    private var starButtons: [UIButton] = []
    /// PhotoColorLabel.allCases と同順のカラーボタン
    private var colorButtons: [UIButton] = []

    private let size: PhotoViewerOverlayButtonSize
    private let glassBackdrop: GlassBackdropView

    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.spacing = 0
        stack.alignment = .center
        return stack
    }()

    // 星とカラーラベルの間の区切り線
    private let separatorView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = UIColor.white.withAlphaComponent(0.25)
        return v
    }()

    // MARK: - 初期化

    public init(size: PhotoViewerOverlayButtonSize) {
        self.size = size
        glassBackdrop = GlassBackdropView(cornerRadius: size.cornerRadius)
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        setupViews()
        setRating(0)
        setColorLabel(nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - セットアップ

    private func setupViews() {
        addSubview(glassBackdrop)
        glassBackdrop.contentView.addSubview(stackView)

        // ボタン幅に収まるよう、シンボルのpointSizeは実際の描画幅より小さめに指定する
        let iconConfig = UIImage.SymbolConfiguration(pointSize: size.iconPointSize)
        let buttonWidth = size.ratingButtonWidth
        let buttonHeight = size.barHeight

        // 星ボタン（1〜5）: サイズ設定に応じた幅×高さ
        for position in 1...5 {
            var config = UIButton.Configuration.borderless()
            config.image = UIImage(systemName: "star")
            config.preferredSymbolConfigurationForImage = iconConfig
            config.baseForegroundColor = .white
            config.contentInsets = .zero
            let button = UIButton(configuration: config)
            button.tag = position
            button.addTarget(self, action: #selector(starTapped(_:)), for: .touchUpInside)
            NSLayoutConstraint.activate([
                button.widthAnchor.constraint(equalToConstant: buttonWidth),
                button.heightAnchor.constraint(equalToConstant: buttonHeight),
            ])
            starButtons.append(button)
            stackView.addArrangedSubview(button)
        }

        // 区切り線（スタック内で高さを抑えるためコンテナに載せる）
        let separatorContainer = UIView()
        separatorContainer.addSubview(separatorView)
        NSLayoutConstraint.activate([
            separatorContainer.widthAnchor.constraint(equalToConstant: 9),
            separatorContainer.heightAnchor.constraint(equalToConstant: buttonHeight),
            separatorView.centerXAnchor.constraint(equalTo: separatorContainer.centerXAnchor),
            separatorView.centerYAnchor.constraint(equalTo: separatorContainer.centerYAnchor),
            separatorView.widthAnchor.constraint(equalToConstant: 1),
            separatorView.heightAnchor.constraint(equalToConstant: buttonHeight / 2),
        ])
        stackView.addArrangedSubview(separatorContainer)

        // カラーラベルボタン（6色）: 星ボタンと同じ寸法
        for (index, label) in PhotoColorLabel.allCases.enumerated() {
            var config = UIButton.Configuration.borderless()
            config.image = UIImage(systemName: "circle.fill")
            config.preferredSymbolConfigurationForImage = iconConfig
            config.baseForegroundColor = label.uiColor
            config.contentInsets = .zero
            let button = UIButton(configuration: config)
            button.tag = index
            button.addTarget(self, action: #selector(colorTapped(_:)), for: .touchUpInside)
            NSLayoutConstraint.activate([
                button.widthAnchor.constraint(equalToConstant: buttonWidth),
                button.heightAnchor.constraint(equalToConstant: buttonHeight),
            ])
            colorButtons.append(button)
            stackView.addArrangedSubview(button)
        }

        NSLayoutConstraint.activate([
            glassBackdrop.topAnchor.constraint(equalTo: topAnchor),
            glassBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            glassBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            glassBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: buttonHeight),

            stackView.centerYAnchor.constraint(equalTo: glassBackdrop.contentView.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: glassBackdrop.contentView.leadingAnchor, constant: 6),
            stackView.trailingAnchor.constraint(equalTo: glassBackdrop.contentView.trailingAnchor, constant: -6),
        ])
    }

    // MARK: - 表示更新

    /// 現在のレーティングに合わせて星の塗りつぶし状態を更新する
    public func setRating(_ rating: Int) {
        for (index, button) in starButtons.enumerated() {
            let filled = index < rating
            var config = button.configuration ?? .borderless()
            config.image = UIImage(systemName: filled ? "star.fill" : "star")
            config.baseForegroundColor = .white
            button.configuration = config
        }
    }

    /// 現在のカラーラベルに合わせて選択状態を更新する
    public func setColorLabel(_ label: PhotoColorLabel?) {
        for (index, button) in colorButtons.enumerated() {
            let selected = PhotoColorLabel.allCases[index] == label
            var config = button.configuration ?? .borderless()
            // 選択中はリング付きのシンボルで示す
            config.image = UIImage(systemName: selected ? "circle.inset.filled" : "circle.fill")
            button.configuration = config
        }
    }

    // MARK: - アクション

    @objc private func starTapped(_ sender: UIButton) {
        onStarTapped?(sender.tag)
    }

    @objc private func colorTapped(_ sender: UIButton) {
        onColorTapped?(PhotoColorLabel.allCases[sender.tag])
    }
}
