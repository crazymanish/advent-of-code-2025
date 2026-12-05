import XCTest
@testable import Day05

final class Day05Tests: XCTestCase {
    func testPart1MatchesPuzzleExample() throws {
        let day = try Day05(input: "[9] [*9] [/2] [1->9] [oct] [bksp]")
        XCTAssertEqual(try day.part1(), 4_268)
    }

    func testPart2MatchesPuzzleExample() throws {
        let day = try Day05(input: "[9] [*9] [/2] [1->9] [oct] [bksp]")
        XCTAssertEqual(try day.part2(), 35_332_647)
    }

    func testFourDigitLimitOnlyAppliesToPart2() throws {
        let day = try Day05(input: "[99]")
        XCTAssertEqual(try day.part1(), 99 + 9_999 + 999_999)
        XCTAssertEqual(try day.part2(), 99 + 9_999)
    }

    func testReplacementCanMoveZeroAndBackspaceCanReturnToIt() throws {
        let day = try Day05(input: "[0->2]\n[bksp]")
        XCTAssertEqual(try day.part1(), 2)
        XCTAssertEqual(try day.part2(), 2)
    }
}
