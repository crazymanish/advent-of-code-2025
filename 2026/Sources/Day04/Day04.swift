import Foundation

struct Day04 {
    let input: String

    /// O(N + Σ(Kᵢ × Pᵢ)) time and O(R + L) extra space.
    /// N is the input size, R the line count, and L the longest barcode.
    /// For line i, Kᵢ is the known-color count and Pᵢ the minimum period.
    func part1() -> Int {
        input.split(whereSeparator: \.isNewline).reduce(0) { total, line in
            total + Self.minimumInstructions(for: line.utf8)
        }
    }

    /// O(N + K × P) time and O(N) extra space for the joined barcode.
    /// K is the number of known colors and P is the minimum period.
    func part2() -> Int {
        let barcode = input.utf8.lazy.filter { byte in
            byte != UInt8(ascii: "\n") && byte != UInt8(ascii: "\r")
        }
        return Self.minimumInstructions(for: barcode)
    }

    private static func minimumInstructions(for barcode: some Sequence<UInt8>) -> Int {
        var known: [(position: Int, color: UInt8)] = []
        var length = 0
        for color in barcode {
            if color != UInt8(ascii: "?") {
                known.append((length, color))
            }
            length += 1
        }
        guard length > 1, known.count > 1 else { return min(length, 1) }

        // Tag slots with the period being tested so they can be reused
        // across candidates without clearing the array each time.
        var slots = Array(repeating: (period: 0, color: UInt8(0)), count: length)
        periods: for period in 1..<length {
            for entry in known {
                let slot = entry.position % period
                if slots[slot].period != period {
                    slots[slot] = (period, entry.color)
                } else if slots[slot].color != entry.color {
                    continue periods
                }
            }
            return period
        }

        // The entire barcode is always a valid period.
        return length
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day04/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = Day04(input: input)
            print("Day 04 — Perilous Pier")
            print("Part 1: \(day.part1())")
            print("Part 2: \(day.part2())")
        } catch {
            fputs("Day 04 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
