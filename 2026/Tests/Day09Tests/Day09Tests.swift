import XCTest
@testable import Day09

final class Day09Tests: XCTestCase {
    private let small = """
        ...#..
        ......
        F...F.
        L..7..
        ......
        ...#..
        """

    private let large = """
        ..........
        .|.F..|...
        ..|....-..
        ...L.F-..J
        L...#...-.
        .....-...|
        ..7#L..|..
        |.........
        ..||..-.-.
        ..........
        """

    func testPart1MatchesAllThreePrintTimes() throws {
        XCTAssertEqual(try Day09(input: small).part1(), 290_521)
        XCTAssertEqual(try Day09(input: "F-7\n|#|\nL-J").part1(), 50_104)
        XCTAssertEqual(try Day09(input: large).part1(), 1_853_455)
    }

    func testPart2MatchesBothRepairedExamples() throws {
        XCTAssertEqual(try Day09(input: small).part2(), 662_985)
        XCTAssertEqual(try Day09(input: large).part2(), 2_663_193)
    }

    func testPart2RejectsSeparateClosedLoops() throws {
        let day = try Day09(input: "F7#F7\nLJ#LJ")
        XCTAssertThrowsError(try day.part2())
    }
}
