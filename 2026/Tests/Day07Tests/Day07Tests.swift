import XCTest
@testable import Day07

final class Day07Tests: XCTestCase {
    func testPart1MatchesPuzzleExample() throws {
        let input = """
            A is at 10606,13707
            B is +17,-161 from A
            C is -91,+60 from D
            E is at 10379,13888
            G is +0,-0 from H
            SHOVEL is between F and C
            F is at 9960,13817
            D is between E and B
            """
        XCTAssertEqual(try Day07(input: input).part1(), .init(x: 10185, y: 13797))
    }

    func testPart2CombinesTwoCluesAboutTheSameLocation() throws {
        let input = """
            M is between X and A
            M is at 10,20
            A is +4,-2 from X
            """
        XCTAssertEqual(try Day07(input: input).part2(), .init(x: 8, y: 21))
    }

    func testPart1KeepsFractionalMidpointsExact() throws {
        let input = """
            A is at 0,0
            B is at 1,1
            C is at 7,7
            D is between A and B
            E is between A and C
            SHOVEL is between D and E
            """
        XCTAssertEqual(try Day07(input: input).part1(), .init(x: 2, y: 2))
    }

    func testPart2RejectsAnUndeterminedTarget() throws {
        let input = "M is between X and A\nM is at 10,20"
        XCTAssertThrowsError(try Day07(input: input).part2())
    }
}
