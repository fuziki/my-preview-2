import Core
import Foundation
import MocksForTest
import Testing
@testable import FileBrowser

struct FileBrowserAdvancedSettingsViewModelTests {

    private func makeViewModel(
        appIconService: MockAppIconService = MockAppIconService(),
        isRatingEnabled: Bool = true,
        isRatingOnSaveEnabled: Bool = true,
        pipAutoAdvanceIntervalSeconds: Int = 5,
        buttonAutoAdvanceIntervalMilliseconds: Int = 120,
        overlayButtonSize: PhotoViewerOverlayButtonSize = .small,
        onRatingEnabledChange: @escaping (Bool) -> Void = { _ in },
        onRatingOnSaveEnabledChange: @escaping (Bool) -> Void = { _ in },
        onPipAutoAdvanceIntervalSecondsChange: @escaping (Int) -> Void = { _ in },
        onButtonAutoAdvanceIntervalMillisecondsChange: @escaping (Int) -> Void = { _ in },
        onOverlayButtonSizeChange: @escaping (PhotoViewerOverlayButtonSize) -> Void = { _ in },
        onClearCacheRequested: @escaping () -> (isRatingEnabled: Bool, isRatingOnSaveEnabled: Bool, pipAutoAdvanceIntervalSeconds: Int, buttonAutoAdvanceIntervalMilliseconds: Int, overlayButtonSize: PhotoViewerOverlayButtonSize) = {
            (isRatingEnabled: true, isRatingOnSaveEnabled: true, pipAutoAdvanceIntervalSeconds: 5, buttonAutoAdvanceIntervalMilliseconds: 120, overlayButtonSize: .small)
        }
    ) -> FileBrowserAdvancedSettingsViewModel {
        FileBrowserAdvancedSettingsViewModel(
            dependencies: FileBrowserAdvancedSettingsDependencies(appIconService: appIconService),
            isRatingEnabled: isRatingEnabled,
            isRatingOnSaveEnabled: isRatingOnSaveEnabled,
            pipAutoAdvanceIntervalSeconds: pipAutoAdvanceIntervalSeconds,
            buttonAutoAdvanceIntervalMilliseconds: buttonAutoAdvanceIntervalMilliseconds,
            overlayButtonSize: overlayButtonSize,
            onRatingEnabledChange: onRatingEnabledChange,
            onRatingOnSaveEnabledChange: onRatingOnSaveEnabledChange,
            onPipAutoAdvanceIntervalSecondsChange: onPipAutoAdvanceIntervalSecondsChange,
            onButtonAutoAdvanceIntervalMillisecondsChange: onButtonAutoAdvanceIntervalMillisecondsChange,
            onOverlayButtonSizeChange: onOverlayButtonSizeChange,
            onClearCacheRequested: onClearCacheRequested
        )
    }

    @Test
    func init_setsInitialValues() {
        let viewModel = makeViewModel(
            isRatingEnabled: true,
            pipAutoAdvanceIntervalSeconds: 7,
            buttonAutoAdvanceIntervalMilliseconds: 200,
            overlayButtonSize: .large
        )

        #expect(viewModel.isRatingEnabled == true)
        #expect(viewModel.pipAutoAdvanceIntervalSeconds == 7)
        #expect(viewModel.buttonAutoAdvanceIntervalMilliseconds == 200)
        #expect(viewModel.overlayButtonSize == .large)
    }

    @Test
    func pipAutoAdvanceIntervalSecondsRange_matchesUserDefaultsSettingsRange() {
        #expect(
            FileBrowserAdvancedSettingsViewModel.pipAutoAdvanceIntervalSecondsRange
                == UserDefaultsSettings.pipAutoAdvanceIntervalSecondsRange
        )
    }

    @Test
    func buttonAutoAdvanceIntervalMillisecondsRange_matchesUserDefaultsSettingsRange() {
        #expect(
            FileBrowserAdvancedSettingsViewModel.buttonAutoAdvanceIntervalMillisecondsRange
                == UserDefaultsSettings.buttonAutoAdvanceIntervalMillisecondsRange
        )
    }

    @Test
    func setIsRatingEnabled_notifiesOnRatingEnabledChange() {
        var changedValues: [Bool] = []
        let viewModel = makeViewModel(onRatingEnabledChange: { changedValues.append($0) })

        viewModel.isRatingEnabled = false

        #expect(changedValues == [false])
    }

    @Test
    func setIsRatingOnSaveEnabled_notifiesOnRatingOnSaveEnabledChange() {
        var changedValues: [Bool] = []
        let viewModel = makeViewModel(onRatingOnSaveEnabledChange: { changedValues.append($0) })

        viewModel.isRatingOnSaveEnabled = false

        #expect(changedValues == [false])
    }

    @Test
    func setPipAutoAdvanceIntervalSeconds_notifiesOnPipAutoAdvanceIntervalSecondsChange() {
        var changedValues: [Int] = []
        let viewModel = makeViewModel(onPipAutoAdvanceIntervalSecondsChange: { changedValues.append($0) })

        viewModel.pipAutoAdvanceIntervalSeconds = 15

        #expect(changedValues == [15])
    }

    @Test
    func setButtonAutoAdvanceIntervalMilliseconds_notifiesOnButtonAutoAdvanceIntervalMillisecondsChange() {
        var changedValues: [Int] = []
        let viewModel = makeViewModel(onButtonAutoAdvanceIntervalMillisecondsChange: { changedValues.append($0) })

        viewModel.buttonAutoAdvanceIntervalMilliseconds = 300

        #expect(changedValues == [300])
    }

    @Test
    func clearCache_appliesReturnedDefaults_toCurrentProperties() {
        let viewModel = makeViewModel(
            isRatingEnabled: false,
            isRatingOnSaveEnabled: false,
            pipAutoAdvanceIntervalSeconds: 20,
            buttonAutoAdvanceIntervalMilliseconds: 400,
            overlayButtonSize: .large,
            onClearCacheRequested: {
                (isRatingEnabled: true, isRatingOnSaveEnabled: true, pipAutoAdvanceIntervalSeconds: 3, buttonAutoAdvanceIntervalMilliseconds: 90, overlayButtonSize: .small)
            }
        )

        viewModel.clearCache()

        #expect(viewModel.isRatingEnabled == true)
        #expect(viewModel.isRatingOnSaveEnabled == true)
        #expect(viewModel.pipAutoAdvanceIntervalSeconds == 3)
        #expect(viewModel.buttonAutoAdvanceIntervalMilliseconds == 90)
        #expect(viewModel.overlayButtonSize == .small)
    }

    @Test
    func clearCache_notifiesAllOnChangeCallbacks_withDefaults() {
        var ratingChanges: [Bool] = []
        var intervalChanges: [Int] = []
        var buttonIntervalChanges: [Int] = []
        var sizeChanges: [PhotoViewerOverlayButtonSize] = []
        let viewModel = makeViewModel(
            isRatingEnabled: false,
            pipAutoAdvanceIntervalSeconds: 20,
            buttonAutoAdvanceIntervalMilliseconds: 400,
            overlayButtonSize: .large,
            onRatingEnabledChange: { ratingChanges.append($0) },
            onPipAutoAdvanceIntervalSecondsChange: { intervalChanges.append($0) },
            onButtonAutoAdvanceIntervalMillisecondsChange: { buttonIntervalChanges.append($0) },
            onOverlayButtonSizeChange: { sizeChanges.append($0) },
            onClearCacheRequested: {
                (isRatingEnabled: true, isRatingOnSaveEnabled: true, pipAutoAdvanceIntervalSeconds: 3, buttonAutoAdvanceIntervalMilliseconds: 90, overlayButtonSize: .small)
            }
        )

        viewModel.clearCache()

        #expect(ratingChanges == [true])
        #expect(intervalChanges == [3])
        #expect(buttonIntervalChanges == [90])
        #expect(sizeChanges == [.small])
    }

    @Test
    func setOverlayButtonSize_notifiesOnOverlayButtonSizeChange() {
        var changedValues: [PhotoViewerOverlayButtonSize] = []
        let viewModel = makeViewModel(onOverlayButtonSizeChange: { changedValues.append($0) })

        viewModel.overlayButtonSize = .medium

        #expect(changedValues == [.medium])
    }

    // MARK: - アプリアイコン

    private struct IconChangeError: Error {}

    @Test
    func init_readsCurrentAppIconColorFromService() {
        let viewModel = makeViewModel(appIconService: MockAppIconService(currentColor: .blue))

        #expect(viewModel.appIconColor == .blue)
    }

    @Test
    func selectAppIconColor_updatesServiceAndState() async {
        let service = MockAppIconService(currentColor: .red)
        let viewModel = makeViewModel(appIconService: service)

        await viewModel.selectAppIconColor(.green)

        #expect(viewModel.appIconColor == .green)
        #expect(service.currentColor == .green)
        #expect(service.setColorCallCount == 1)
    }

    @Test
    func selectAppIconColor_sameColor_doesNotCallService() async {
        let service = MockAppIconService(currentColor: .pink)
        let viewModel = makeViewModel(appIconService: service)

        await viewModel.selectAppIconColor(.pink)

        #expect(service.setColorCallCount == 0)
    }

    @Test
    func selectAppIconColor_onFailure_keepsPreviousColor() async {
        let service = MockAppIconService(currentColor: .red)
        service.errorToThrow = IconChangeError()
        let viewModel = makeViewModel(appIconService: service)

        await viewModel.selectAppIconColor(.yellow)

        #expect(viewModel.appIconColor == .red)
    }
}
