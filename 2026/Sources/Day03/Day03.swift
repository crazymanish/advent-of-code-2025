import Foundation

struct Day03 {
    private struct Point: Hashable {
        let x: Int
        let y: Int
    }

    private struct InvalidMap: LocalizedError {
        var errorDescription: String? {
            "Expected a rectangular map containing only '.' and '#'."
        }
    }

    private let width: Int
    private let height: Int
    private let trees: Set<Point>

    init(input: String) throws {
        var rows = input.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
        while rows.last?.isEmpty == true {
            rows.removeLast()
        }
        guard let width = rows.first?.utf8.count, width > 0 else {
            throw InvalidMap()
        }

        var trees: Set<Point> = []
        for (y, row) in rows.enumerated() {
            guard row.utf8.count == width else { throw InvalidMap() }
            for (x, cell) in row.utf8.enumerated() {
                switch cell {
                case UInt8(ascii: "#"): trees.insert(Point(x: x, y: y))
                case UInt8(ascii: "."): break
                default: throw InvalidMap()
                }
            }
        }

        self.width = width
        self.height = rows.count
        self.trees = trees
    }

    /// O(T × min(width, height)) time and O(1) extra space after parsing.
    func part1() -> Int {
        var squares = 0
        for corner in trees {
            let limit = min(width - corner.x, height - corner.y)
            for side in 1..<limit {
                let right = corner.x + side
                let bottom = corner.y + side
                if trees.contains(Point(x: right, y: corner.y)),
                   trees.contains(Point(x: corner.x, y: bottom)),
                   trees.contains(Point(x: right, y: bottom)) {
                    squares += 1
                }
            }
        }
        return squares
    }

    /// O(T²) time and O(T) extra space after parsing, for T trees.
    func part2() -> Int {
        let points = Array(trees)
        var diagonals = 0
        for (index, start) in points.enumerated() {
            for end in points[(index + 1)...] {
                let dx = end.x - start.x
                let dy = end.y - start.y
                // Rotate around the midpoint. Double the coordinates so
                // half-integer corners can be detected without rounding.
                let sumX = start.x + end.x
                let sumY = start.y + end.y
                let doubledX = sumX - dy
                let doubledY = sumY + dx
                guard doubledX.isMultiple(of: 2), doubledY.isMultiple(of: 2) else {
                    continue
                }

                let corner = Point(x: doubledX / 2, y: doubledY / 2)
                let opposite = Point(x: sumX - corner.x, y: sumY - corner.y)
                if trees.contains(corner), trees.contains(opposite) {
                    diagonals += 1
                }
            }
        }
        return diagonals / 2
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day03/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day03(input: input)
            print("Day 03 — Foggy Forest")
            print("Part 1: \(day.part1())")
            print("Part 2: \(day.part2())")
        } catch {
            fputs("Day 03 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
