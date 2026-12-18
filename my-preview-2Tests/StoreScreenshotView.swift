import SwiftUI
import UIKit

/// 寸法はすべてポイント。iPhone 17 Pro の画面全体を撮ると 1206×2622 になる。
struct StoreScreenshotMetrics {
    let screen: CGSize          // 埋め込む画面の実寸
    let safeArea: UIEdgeInsets
    let displayWidth: CGFloat   // 端末枠の中で表示する幅
    let topPadding, titleSize, titleHeight: CGFloat
    let subtitleGap, subtitleSize, subtitleHeight: CGFloat
    let deviceGap, bezel, radius, shadowRadius, shadowY: CGFloat

    var scale: CGFloat { displayWidth / screen.width }

    static let phone = Self(
        screen: CGSize(width: 402, height: 874),
        safeArea: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0), displayWidth: 282,
        topPadding: 38, titleSize: 33, titleHeight: 87,
        subtitleGap: 13, subtitleSize: 17, subtitleHeight: 23,
        deviceGap: 22, bezel: 5.5, radius: 41, shadowRadius: 15, shadowY: 13)
}

/// 背景グラデーション・飾り・見出し・端末枠付きの画面を並べたストア風の1枚。
struct StoreScreenshotView: View {
    let slide: ScreenshotSlide
    let makeScreen: @MainActor () -> UIViewController

    private let metrics = StoreScreenshotMetrics.phone

    var body: some View {
        let m = metrics
        VStack(spacing: 0) {
            header(m)
            device(m)
                .padding(.top, m.deviceGap)
                // 残りの高さに収め、はみ出した下端は画像の外へ切れるようにする
                .frame(maxHeight: .infinity, alignment: .top)
        }
        .multilineTextAlignment(.center)
        .padding(.top, m.topPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(StoreScreenshotBackground())
        .ignoresSafeArea()
    }

    /// 見出し部分。白文字はここだけに適用する（外側へ付けると埋め込んだ画面のSwiftUI文字まで白くなるため）
    private func header(_ m: StoreScreenshotMetrics) -> some View {
        VStack(spacing: 0) {
            Text(slide.eyebrow)
                .font(.system(size: 12, weight: .bold))
                .tracking(2.4)
                .padding(.horizontal, 14)
                .frame(height: 26)
                .background(.white.opacity(0.22), in: Capsule())
                .overlay(Capsule().strokeBorder(.white.opacity(0.35), lineWidth: 1))
            Text(slide.title)
                .font(.system(size: m.titleSize, weight: .heavy))
                .lineSpacing(m.titleSize * 0.1)
                .minimumScaleFactor(0.7)
                .shadow(color: .black.opacity(0.18), radius: 6, y: 3)
                .frame(height: m.titleHeight)
                .padding(.top, 12)
            Text(slide.subtitle)
                .font(.system(size: m.subtitleSize, weight: .semibold))
                .opacity(0.92)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(height: m.subtitleHeight)
                .padding(.top, m.subtitleGap)
        }
        .foregroundStyle(.white)
    }

    private func device(_ m: StoreScreenshotMetrics) -> some View {
        EmbeddedViewController(make: makeScreen, safeArea: m.safeArea)
            .frame(width: m.screen.width, height: m.screen.height)
            .overlay(alignment: .top) {
                FakeStatusBar(color: slide.statusBarColor)
            }
            .clipShape(RoundedRectangle(cornerRadius: (m.radius - m.bezel) / m.scale, style: .continuous))
            .scaleEffect(m.scale)
            .frame(width: m.screen.width * m.scale, height: m.screen.height * m.scale)
            .padding(m.bezel)
            .background(Color(white: 0.09), in: RoundedRectangle(cornerRadius: m.radius, style: .continuous))
            .shadow(color: .black.opacity(0.3), radius: m.shadowRadius, y: m.shadowY)
            .overlay(alignment: slide.calloutOnTrailingSide ? .bottomTrailing : .bottomLeading) {
                CalloutCard(symbol: slide.callout.symbol, text: slide.callout.text)
                    .rotationEffect(.degrees(slide.calloutOnTrailingSide ? 4 : -4))
                    .offset(x: slide.calloutOnTrailingSide ? 34 : -34, y: -slide.calloutBottomInset)
            }
    }
}

/// グラデーションに光のぼかしとスパークルを重ねた背景
private struct StoreScreenshotBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0xF4 / 255, green: 0x53 / 255, blue: 0x9F / 255),
                         Color(red: 0xCF / 255, green: 0x1C / 255, blue: 0x72 / 255)],
                startPoint: .top, endPoint: .bottom)
            // 端末の後ろの光
            RadialGradient(colors: [.white.opacity(0.38), .clear], center: .center, startRadius: 0, endRadius: 230)
                .frame(width: 460, height: 460)
                .offset(y: 190)
            Circle().fill(.white.opacity(0.10)).frame(width: 300)
                .offset(x: 150, y: -330)
            Circle().fill(.white.opacity(0.07)).frame(width: 260)
                .offset(x: -170, y: 380)
            sparkle(size: 20, opacity: 0.85).offset(x: -150, y: -360)
            sparkle(size: 12, opacity: 0.6).offset(x: -176, y: -296)
            sparkle(size: 26, opacity: 0.8).offset(x: 154, y: -272)
            sparkle(size: 14, opacity: 0.55).offset(x: 168, y: -378)
        }
        .clipped()
    }

    private func sparkle(size: CGFloat, opacity: Double) -> some View {
        Image(systemName: "sparkle")
            .font(.system(size: size, weight: .bold))
            .foregroundStyle(.white.opacity(opacity))
    }
}

/// 端末の端に重ねる、アイコン付きの小さなカード
private struct CalloutCard: View {
    let symbol: String
    let text: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color(red: 0xCF / 255, green: 0x1C / 255, blue: 0x72 / 255))
            Text(text)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color(white: 0.12))
                .lineLimit(1)
        }
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(.white, in: Capsule())
        .shadow(color: .black.opacity(0.25), radius: 10, y: 5)
    }
}

private extension ScreenshotSlide {
    /// 一覧は明るい背景、ビューアーは写真が全面に出るので白
    var statusBarColor: Color {
        switch self {
        case .list, .filter: .black
        case .rating, .exif: .white
        }
    }
}

/// 既存のViewControllerをSwiftUIへ埋め込む。端末のセーフエリアを再現するため additionalSafeAreaInsets を与える。
struct EmbeddedViewController: UIViewControllerRepresentable {
    let make: @MainActor () -> UIViewController
    let safeArea: UIEdgeInsets

    func makeUIViewController(context: Context) -> UIViewController {
        let viewController = make()
        viewController.additionalSafeAreaInsets = safeArea
        viewController.overrideUserInterfaceStyle = .light
        return viewController
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

/// 撮影画像には本物のステータスバーが写らないので、描いて重ねる
private struct FakeStatusBar: View {
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Text("9:41")
            Spacer()
            Image(systemName: "cellularbars")
            Image(systemName: "wifi")
            Image(systemName: "battery.100percent")
        }
        .font(.system(size: 17, weight: .semibold))
        .foregroundStyle(color)
        .padding(.horizontal, 34)
        .frame(height: 65)
        .overlay {
            Capsule().fill(.black).frame(width: 125, height: 37)
        }
    }
}
