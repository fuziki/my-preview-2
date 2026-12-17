import Testing
@testable import Core

struct AppIconColorTests {

    @Test
    func alternateIconName_redIsPrimaryIcon() {
        #expect(AppIconColor.red.alternateIconName == nil)
    }

    @Test(arguments: [
        (AppIconColor.green, "AppIcon-Green"),
        (AppIconColor.yellow, "AppIcon-Yellow"),
        (AppIconColor.blue, "AppIcon-Blue"),
        (AppIconColor.pink, "AppIcon-Pink"),
    ])
    func alternateIconName_matchesIconFileName(color: AppIconColor, expected: String) {
        #expect(color.alternateIconName == expected)
    }

    @Test
    func initFromAlternateIconName_roundTripsAllCases() {
        for color in AppIconColor.allCases {
            #expect(AppIconColor(alternateIconName: color.alternateIconName) == color)
        }
    }

    @Test
    func initFromAlternateIconName_unknownNameFallsBackToRed() {
        #expect(AppIconColor(alternateIconName: "AppIcon-Unknown") == .red)
    }
}
