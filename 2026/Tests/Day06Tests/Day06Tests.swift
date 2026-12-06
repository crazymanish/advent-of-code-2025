import XCTest
@testable import Day06

final class Day06Tests: XCTestCase {
    private let example = """
        7-8
        6-9,8
        1-4,6
        5-7,6,2
        9-2,4
        3-1
        8-3
        """

    func testPart1FindsExampleCenter() throws {
        XCTAssertEqual(try Day06(input: example).part1(), 6)
    }

    func testPart2PlacesExampleTarget() throws {
        let day = try Day06(input: example)
        let anchors: [Int: Day06.Point] = [
            1: .init(x: 11, y: 20),
            2: .init(x: 10, y: 22),
            3: .init(x: 12, y: 20)
        ]
        XCTAssertEqual(try day.part2(anchors: anchors, target: 7), .init(x: 12, y: 22))
    }

    func testPart2RejectsAnAmbiguousOrientation() throws {
        let day = try Day06(input: example)
        let anchors: [Int: Day06.Point] = [
            1: .init(x: 11, y: 20),
            3: .init(x: 12, y: 20)
        ]
        XCTAssertThrowsError(try day.part2(anchors: anchors, target: 7))
    }
}
