import XCTest
@testable import Day04

final class Day04Tests: XCTestCase {
    func testPart1MatchesEachExampleAndTotal() {
        let examples = [
            ("rgbrgbrgbr", 3), ("?rv", 2), ("o??v???y", 5),
            ("??bg?v??", 4), ("??b?????", 1), ("???", 1)
        ]
        for (barcode, expected) in examples {
            XCTAssertEqual(Day04(input: barcode).part1(), expected, "Barcode: \(barcode)")
        }

        let input = examples.map { $0.0 }.joined(separator: "\n")
        XCTAssertEqual(Day04(input: input).part1(), 16)
    }

    func testPart2JoinsLinesBeforeFindingMinimum() {
        let input = """
            rro??
            ?g
            ?g???
            ??r?????
            ??g?
            ??
            yy?v?o
            ???v
            b?g??
            ?y??v?or
            ????r?o
            ??
            ?????
            ?r??v?r
            """
        XCTAssertEqual(Day04(input: input).part2(), 16)
    }
}
