import XCTest
@testable import Day10

final class Day10Tests: XCTestCase {
    private let examples = [
        """
        ###################
        #@#...#@....#@....#
        #.#.#.#.###.#.#####
        #...#.#.#.#.#.#...#
        #.#####.#.#.#.#.#.#
        #....S#...#S#...#S#
        ###################
        """,
        """
        #########################
        #@..#.#@....#@..#.#@....#
        #.###.#.#####.#.#.#####.#
        #.....#.#...#.#.#.#.#...#
        #####.#.#.###.###.#.#.###
        #....S#....S#....S#....S#
        #########################
        """,
        """
        #########################
        #@..#...#@....#.#@......#
        #.#.#.#.#.#####.#.#.#####
        #.#...#.#.#.....#.#.....#
        #.#######.#.###.#.#####.#
        #...#...#.#...#.#.#...#.#
        #.#.#.###.###.#.#.###.#.#
        #.#....S#.....#S#...#..S#
        #########################
        """
    ]

    func testPart1MatchesEachExampleAndProduct() throws {
        let results = try examples.map { try Day10(input: $0).part1() }
        XCTAssertEqual(results, [28, 36, 48])
        XCTAssertEqual(try Day10(input: examples.joined(separator: "\n\n")).part1(), 48_384)
    }

    func testPart2MatchesEachExampleAndProduct() throws {
        let results = try examples.map { try Day10(input: $0).part2() }
        XCTAssertEqual(results, [21, 16, 34])
        XCTAssertEqual(try Day10(input: examples.joined(separator: "\n\n")).part2(), 11_424)
    }

    func testSheltersDoNotStopRobotsFromFollowingBroadcasts() throws {
        let day = try Day10(input: "#########\n#@.S#S.@#\n#########")
        XCTAssertEqual(try day.part1(), 4)
        // The two local positions preserve their order under every broadcast,
        // so swapping their positions to reach both shelters is impossible.
        XCTAssertThrowsError(try day.part2())
    }
}
