import XCTest
@testable import Day11

final class Day11Tests: XCTestCase {
    private let example = """
        acc = acc + 48 if acc < 460
        acc = 1538 - acc
        acc = 2109 - acc if acc > 1055
        acc = acc + 513
        acc = acc + -8 if acc > 1554
        acc = 3937 - acc
        acc = 4773 - acc if acc > 2385
        acc = acc + 1 if acc > 2380
        acc = 4765 - acc if acc < 2382
        acc = acc + -1 if acc < 2384
        acc = 4769 - acc if acc < 2385
        acc = acc + -359
        """

    func testPart1MatchesExample() throws {
        XCTAssertEqual(try Day11(input: example).part1(), 3_545)
    }

    func testPart2FindsTheExactExampleLocations() throws {
        let day = try Day11(input: example)
        let expected = [
            412, 415, 416, 421, 422, 423, 424, 429, 430, 433, 438, 441, 442, 447,
            448, 449, 450, 455, 456, 459, 460, 463, 464, 469, 470, 471, 472, 477,
            478, 481, 486, 489, 490, 495, 496, 497, 498, 503, 504, 507
        ]
        XCTAssertEqual(try day.locationRanges(producing: 2026).flatMap { Array($0) }, expected)
        XCTAssertEqual(try day.part2(), 40)
    }

    func testReverseSearchKeepsNegativeLocationsAndTheSkippedThreshold() throws {
        let day = try Day11(input: "acc = acc + 2 if acc < 0")
        XCTAssertEqual(try day.locationRanges(producing: 0), [(-2)...(-2), 0...0])
    }

    func testGreaterThanDoesNotExecuteAtEquality() throws {
        let day = try Day11(input: "acc = acc + 10 if acc > 2026")
        XCTAssertEqual(try day.part1(), 2026)
        XCTAssertEqual(try day.locationRanges(producing: 2036), [])
    }
}
