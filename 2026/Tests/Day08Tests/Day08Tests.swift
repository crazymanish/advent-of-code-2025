import XCTest
@testable import Day08

final class Day08Tests: XCTestCase {
    private let example = """
        Seed: abcde
        Password start: 60
        Password length: 8
        """

    func testPart1MatchesPuzzleExample() throws {
        XCTAssertEqual(try Day08(input: example).part1(), "dceacbed")
    }

    func testPart2MatchesLargeOffsetExample() throws {
        XCTAssertEqual(try Day08(input: example).part2(), "edebcaac")
    }

    func testPart1ReadsAcrossSeedAndAppendedBlocks() throws {
        let input = "Seed: abcde\nPassword start: 5\nPassword length: 5"
        XCTAssertEqual(try Day08(input: input).part1(), "eacbe")
    }

    func testPart2RejectsAnOverflowingStart() throws {
        let input = "Seed: abcde\nPassword start: \(Int.max)\nPassword length: 1"
        let day = try Day08(input: input)
        XCTAssertThrowsError(try day.part2())
    }
}
