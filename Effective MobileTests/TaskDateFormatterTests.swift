import XCTest
@testable import Effective_Mobile

final class TaskDateFormatterTests: XCTestCase {
    func testDisplayString_formatsDate() {
        var components = DateComponents()
        components.year = 2024
        components.month = 10
        components.day = 9
        let calendar = Calendar(identifier: .gregorian)
        let date = calendar.date(from: components)!

        let formatted = TaskDateFormatter.displayString(from: date)

        XCTAssertEqual(formatted, "09/10/24")
    }
}
