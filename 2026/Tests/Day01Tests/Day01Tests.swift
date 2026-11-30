import Foundation
import XCTest
@testable import Day01

final class Day01Tests: XCTestCase {
    func testInputIsReadWithoutChangingItsContents() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        try "first\nsecond\n".write(to: url, atomically: true, encoding: .utf8)

        XCTAssertEqual(try loadInput(at: url), "first\nsecond\n")
    }

    func testMissingInputThrows() {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        XCTAssertThrowsError(try loadInput(at: url))
    }
}
