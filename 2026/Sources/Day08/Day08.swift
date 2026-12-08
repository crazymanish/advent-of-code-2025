import Foundation

struct Day08 {
    private enum InputError: LocalizedError {
        case invalidParameters
        case positionOverflow
        case seedTooShort

        var errorDescription: String? {
            switch self {
            case .invalidParameters:
                return "Expected a seed and positive password start and length."
            case .positionOverflow:
                return "The requested password position exceeds the integer range."
            case .seedTooShort:
                return "The seed does not contain enough letters for the extension."
            }
        }
    }

    private let seed: [Character]
    private let start: Int
    private let length: Int

    init(input: String) throws {
        var fields: [Substring: String] = [:]
        for line in input.split(whereSeparator: \.isNewline) {
            let parts = line.split(separator: ":", maxSplits: 1)
            guard parts.count == 2, fields[parts[0]] == nil else {
                throw InputError.invalidParameters
            }
            fields[parts[0]] = parts[1].trimmingCharacters(in: .whitespaces)
        }
        guard fields.count == 3, let seed = fields["Seed"], !seed.isEmpty, seed.allSatisfy(\.isLetter),
              let start = fields["Password start"].flatMap({ Int($0) }), start > 0,
              let length = fields["Password length"].flatMap({ Int($0) }), length > 0 else {
            throw InputError.invalidParameters
        }
        self.seed = Array(seed)
        self.start = start
        self.length = length
    }

    /// O(L log(P + 1)) time and O(L) extra space after parsing,
    /// for L password letters ending at position P.
    func part1() throws -> String {
        try password(startingAt: start)
    }

    /// Uses the same time and space bounds as Part 1, with the shifted position P.
    func part2() throws -> String {
        let shifted = start.addingReportingOverflow(100_000_000_000_000)
        guard !shifted.overflow else { throw InputError.positionOverflow }
        return try password(startingAt: shifted.partialValue)
    }

    private func password(startingAt firstPosition: Int) throws -> String {
        let first = firstPosition - 1
        let last = first.addingReportingOverflow(length - 1)
        guard !last.overflow else { throw InputError.positionOverflow }
        // A one-letter seed permits step 1, but step 2 needs a third source letter.
        if seed.count == 1, last.partialValue > 1 { throw InputError.seedTooShort }

        var result = ""
        for index in first...last.partialValue {
            result.append(letter(at: index))
        }
        return result
    }

    private func letter(at index: Int) -> Character {
        var position = index
        while position >= seed.count {
            let step = Self.appendingStep(for: position - seed.count + 1)
            let blockStart = seed.count + Self.triangular(step - 1)
            let offset = position - blockStart
            // Step n copies source indices n-1 through 2n-2 in reverse.
            position = 2 * (step - 1) - offset
        }
        return seed[position]
    }

    private static func appendingStep(for appendedCount: Int) -> Int {
        var low = 1
        var high = appendedCount
        while low < high {
            let middle = low + (high - low) / 2
            if triangular(middle) < appendedCount {
                low = middle + 1
            } else {
                high = middle
            }
        }
        return low
    }

    private static func triangular(_ step: Int) -> Int {
        // Divide the even factor first. Saturation is valid for comparison
        // against a requested index, which is itself representable as Int.
        let result = step.isMultiple(of: 2)
            ? (step / 2).multipliedReportingOverflow(by: step + 1)
            : step.multipliedReportingOverflow(by: step / 2 + 1)
        return result.overflow ? Int.max : result.partialValue
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day08/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day08(input: input)
            print("Day 08 — Word Pass")
            print("Part 1: \(try day.part1())")
            print("Part 2: \(try day.part2())")
        } catch {
            fputs("Day 08 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
