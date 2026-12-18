import XCTest
@testable import CleanArchitecture

final class UIStateTests: XCTestCase {
    func testButtonInfosWithSameTitleHaveDistinctIdentity() {
        let first = ButtonInfo(title: "Confirm") {}
        let second = ButtonInfo(title: "Confirm") {}

        XCTAssertNotEqual(first, second)
        XCTAssertEqual(first, first)
    }
}
