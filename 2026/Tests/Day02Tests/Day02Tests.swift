import XCTest
@testable import Day02

final class Day02Tests: XCTestCase {
    func testPart1MatchesPuzzleExamples() throws {
        for (program, expected) in [("obbvb", 16), ("roygbv", 11), ("vbgyor", 30), ("vvvvvv", 35)] {
            XCTAssertEqual(try Day02(input: program).part1(), expected, "Program: \(program)")
        }
    }

    func testPart2MatchesPuzzleExamples() throws {
        let examples = [("rybryb", 32), ("vrvbvg", 33), ("groovyyoyo", 55), ("roygbvroygbvroygbv", 103)]
        for (program, expected) in examples {
            XCTAssertEqual(try Day02(input: program).part2(), expected, "Program: \(program)")
        }
    }
}
