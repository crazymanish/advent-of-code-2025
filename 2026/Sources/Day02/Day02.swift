import Foundation

struct Day02 {
    let input: String

    private static let colors = Array("roygbv")

    private struct InvalidColor: LocalizedError {
        let color: Character

        var errorDescription: String? {
            "Unrecognized waypoint color: \(color)"
        }
    }

    /// O(n) time and O(1) extra space for n input characters.
    func part1() throws -> Int {
        var current = 0
        var distance = 0

        for color in input where !color.isWhitespace {
            let target = try colorIndex(color)
            distance += Self.distance(from: current, to: target)
            current = target
        }
        return distance
    }

    /// O(n) time and O(1) extra space because there are only six colors.
    func part2() throws -> Int {
        var counts = Array(repeating: 0, count: Self.colors.count)
        for color in input where !color.isWhitespace {
            counts[try colorIndex(color)] += 1
        }

        var current = 0
        var distance = 0
        // The current color is always best if any copies remain. Once it
        // runs out, the best available color is next in reverse cycle order.
        let colorOrder = [0] + Self.colors.indices.dropFirst().reversed()
        for target in colorOrder where counts[target] > 0 {
            distance += Self.distance(from: current, to: target)
            distance += (counts[target] - 1) * Self.colors.count
            current = target
        }
        return distance
    }

    private func colorIndex(_ color: Character) throws -> Int {
        guard let index = Self.colors.firstIndex(of: color) else {
            throw InvalidColor(color: color)
        }
        return index
    }

    private static func distance(from current: Int, to target: Int) -> Int {
        let cycle = colors.count
        let offset = target - current
        return offset > 0 ? offset : offset + cycle
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day02/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = Day02(input: input)
            let part1 = try day.part1()
            let part2 = try day.part2()
            print("Day 02 — Fulminating Farmland")
            print("Part 1: \(part1)")
            print("Part 2: \(part2)")
        } catch {
            fputs("Day 02 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
