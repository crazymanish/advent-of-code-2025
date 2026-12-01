import Foundation

func loadInput(at url: URL) throws -> String {
    try String(contentsOf: url, encoding: .utf8)
}

struct Day01 {
    let input: String

    private enum InputError: LocalizedError {
        case invalidID(Substring)
        case tooFewIDs

        var errorDescription: String? {
            switch self {
            case .invalidID(let token):
                return "Invalid container ID: \(token)"
            case .tooFewIDs:
                return "Expected at least three distinct container IDs."
            }
        }
    }

    /// Multiplies the three most frequent IDs.
    /// Time: O(n + k log k). Extra space: O(n + k) for tokens and counts.
    /// Here n is the input length and k is the number of distinct IDs.
    func part1() throws -> Int {
        try productOfThreeIDs(orderedBy: >)
    }

    /// Multiplies the three least frequent IDs.
    /// Time: O(n + k log k). Extra space: O(n + k) for tokens and counts.
    /// Here n is the input length and k is the number of distinct IDs.
    func part2() throws -> Int {
        try productOfThreeIDs(orderedBy: <)
    }

    private func productOfThreeIDs(orderedBy frequencyOrder: (Int, Int) -> Bool) throws -> Int {
        var frequencies: [Int: Int] = [:]
        for token in input.split(whereSeparator: \.isWhitespace) {
            guard let id = Int(token) else {
                throw InputError.invalidID(token)
            }
            frequencies[id, default: 0] += 1
        }

        guard frequencies.count >= 3 else {
            throw InputError.tooFewIDs
        }

        let ranked = frequencies.sorted {
            if $0.value == $1.value {
                return $0.key < $1.key
            }
            return frequencyOrder($0.value, $1.value)
        }
        return ranked.prefix(3).reduce(1) { $0 * $1.key }
    }
}

@main
struct Main {
    static func main() {
        let inputURL = URL(fileURLWithPath: "Sources/Day01/input.txt")
        do {
            let input = try loadInput(at: inputURL)
            let day = Day01(input: input)
            let part1 = try day.part1()
            let part2 = try day.part2()
            print("Day 01 — Dusty Shed")
            print("Part 1: \(part1)")
            print("Part 2: \(part2)")
        } catch {
            fputs("Day 01 (Sources/Day01/input.txt): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
