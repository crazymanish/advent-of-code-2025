import Foundation
import XCTest
@testable import Day01

final class Day01Tests: XCTestCase {
    func testBothPartsMatchPuzzleExample() throws {
        let input = """
            57
            57
            55
            57
            76
            78
            57
            45
            43
            78
            43
            76
            43
            78
            57
            45
            57
            76
            43
            43
            76
            """

        let day = Day01(input: input)
        XCTAssertEqual(try day.part1(), 186_276)
        XCTAssertEqual(try day.part2(), 193_050)
    }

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
