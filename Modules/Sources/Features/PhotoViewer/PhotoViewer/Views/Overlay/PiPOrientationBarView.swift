import Core
import UIKit

/// PiP開始ボタンと画面回転ボタンを1つの座布団にまとめた横長カプセル。
/// 高さ・アイコン構成はRatingLabelBarViewに合わせつつ、ボタンは高さと同じ辺の正方形にしている
/// （小サイズなら32×32）。
final class PiPOrientationBarView: UIView {

    let pipButton: UIButton
    let orientationButton: UIButton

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

    // MARK: - 初期化

    init(size: PhotoViewerOverlayButtonSize, pipSystemImageName: String, orientationSystemImageName: String) {
        self.size = size
        glassBackdrop = GlassBackdropView(cornerRadius: size.cornerRadius)
        // シンボルのpointSizeは実際の描画幅より小さめに指定する（RatingLabelBarViewと同様）
        let iconConfig = UIImage.SymbolConfiguration(pointSize: size.iconPointSize)

        var pipConfig = UIButton.Configuration.borderless()
        pipConfig.image = UIImage(systemName: pipSystemImageName)
        pipConfig.preferredSymbolConfigurationForImage = iconConfig
        pipConfig.baseForegroundColor = .white
        pipConfig.contentInsets = .zero
        pipButton = UIButton(configuration: pipConfig)

        var orientationConfig = UIButton.Configuration.borderless()
        orientationConfig.image = UIImage(systemName: orientationSystemImageName)
        orientationConfig.preferredSymbolConfigurationForImage = iconConfig
        orientationConfig.baseForegroundColor = .white
        orientationConfig.contentInsets = .zero
        orientationButton = UIButton(configuration: orientationConfig)

        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - セットアップ

    private func setupViews() {
        addSubview(glassBackdrop)
        glassBackdrop.contentView.addSubview(stackView)

        // ボタン: サイズ設定に応じた正方形
        let side = size.squareButtonSide
        NSLayoutConstraint.activate([
            pipButton.widthAnchor.constraint(equalToConstant: side),
            pipButton.heightAnchor.constraint(equalToConstant: side),
        ])
        stackView.addArrangedSubview(pipButton)

        NSLayoutConstraint.activate([
            orientationButton.widthAnchor.constraint(equalToConstant: side),
            orientationButton.heightAnchor.constraint(equalToConstant: side),
        ])
        stackView.addArrangedSubview(orientationButton)

        NSLayoutConstraint.activate([
            glassBackdrop.topAnchor.constraint(equalTo: topAnchor),
            glassBackdrop.leadingAnchor.constraint(equalTo: leadingAnchor),
            glassBackdrop.trailingAnchor.constraint(equalTo: trailingAnchor),
            glassBackdrop.bottomAnchor.constraint(equalTo: bottomAnchor),
            heightAnchor.constraint(equalToConstant: side),

            stackView.centerYAnchor.constraint(equalTo: glassBackdrop.contentView.centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: glassBackdrop.contentView.leadingAnchor, constant: 6),
            stackView.trailingAnchor.constraint(equalTo: glassBackdrop.contentView.trailingAnchor, constant: -6),
        ])
    }
}
