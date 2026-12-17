import Core

/// AppIconServiceProtocolのテスト用モック
public final class MockAppIconService: AppIconServiceProtocol {
    public var currentColor: AppIconColor
    public var errorToThrow: (any Error)?
    public private(set) var setColorCallCount = 0

    public init(currentColor: AppIconColor = .red) {
        self.currentColor = currentColor
    }

    public func setColor(_ color: AppIconColor) async throws {
        setColorCallCount += 1
        if let errorToThrow { throw errorToThrow }
        currentColor = color
    }
}
