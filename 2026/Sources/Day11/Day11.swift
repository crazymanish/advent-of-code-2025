import Foundation

struct Day11 {
    private typealias Span = ClosedRange<Int>

    private enum InputError: LocalizedError {
        case invalidInstruction(Substring)
        case integerOverflow

        var errorDescription: String? {
            switch self {
            case .invalidInstruction(let line): return "Invalid instruction: \(line)"
            case .integerOverflow: return "An accumulator value or location count exceeds the integer range."
            }
        }
    }

    private enum Operation {
        case add(Int)
        case reflect(Int)

        func apply(to value: Int) throws -> Int {
            switch self {
            case .add(let amount): return try Day11.checked(value.addingReportingOverflow(amount))
            case .reflect(let origin): return try Day11.checked(origin.subtractingReportingOverflow(value))
            }
        }

        func predecessors(of output: Span) throws -> Span {
            switch self {
            case .add(let amount):
                let lower = try Day11.checked(output.lowerBound.subtractingReportingOverflow(amount))
                let upper = try Day11.checked(output.upperBound.subtractingReportingOverflow(amount))
                return lower...upper
            case .reflect(let origin):
                // Reflection reverses the endpoints.
                let lower = try Day11.checked(origin.subtractingReportingOverflow(output.upperBound))
                let upper = try Day11.checked(origin.subtractingReportingOverflow(output.lowerBound))
                return lower...upper
            }
        }
    }

    private enum Condition {
        case lessThan(Int)
        case greaterThan(Int)

        func matches(_ value: Int) -> Bool {
            switch self {
            case .lessThan(let limit): return value < limit
            case .greaterThan(let limit): return value > limit
            }
        }

        func clip(_ values: Span, executes: Bool) -> Span? {
            let lower = values.lowerBound
            let upper = values.upperBound
            switch (self, executes) {
            case (.lessThan(let limit), true):
                return lower < limit ? lower...min(upper, limit - 1) : nil
            case (.lessThan(let limit), false):
                return upper >= limit ? max(lower, limit)...upper : nil
            case (.greaterThan(let limit), true):
                return upper > limit ? max(lower, limit + 1)...upper : nil
            case (.greaterThan(let limit), false):
                return lower <= limit ? lower...min(upper, limit) : nil
            }
        }
    }

    private struct Instruction {
        let operation: Operation
        let condition: Condition?

        init(line: Substring) throws {
            let words = line.split(whereSeparator: \.isWhitespace)
            guard [5, 9].contains(words.count), words[0] == "acc", words[1] == "=" else {
                throw InputError.invalidInstruction(line)
            }
            if words[2] == "acc", words[3] == "+", let amount = Int(words[4]) {
                operation = .add(amount)
            } else if let origin = Int(words[2]), words[3] == "-", words[4] == "acc" {
                operation = .reflect(origin)
            } else {
                throw InputError.invalidInstruction(line)
            }

            if words.count == 5 {
                condition = nil
            } else {
                guard words[5] == "if", words[6] == "acc", let limit = Int(words[8]) else {
                    throw InputError.invalidInstruction(line)
                }
                switch words[7] {
                case "<": condition = .lessThan(limit)
                case ">": condition = .greaterThan(limit)
                default: throw InputError.invalidInstruction(line)
                }
            }
        }
    }

    private static let itemID = 2026
    private let instructions: [Instruction]

    init(input: String) throws {
        instructions = try input.split(whereSeparator: \.isNewline).map(Instruction.init(line:))
    }

    /// O(N) time and O(1) extra space after parsing N instructions.
    func part1() throws -> Int {
        try instructions.reduce(Self.itemID) { value, instruction in
            if instruction.condition?.matches(value) == false { return value }
            return try instruction.operation.apply(to: value)
        }
    }

    /// O(N × R log(R + 1)) time and O(R) extra space after parsing,
    /// where R is the maximum number of disjoint ranges at any step.
    func part2() throws -> Int {
        try locationRanges(producing: Self.itemID).reduce(0) { total, range in
            let difference = try Self.checked(range.upperBound.subtractingReportingOverflow(range.lowerBound))
            let count = try Self.checked(difference.addingReportingOverflow(1))
            return try Self.checked(total.addingReportingOverflow(count))
        }
    }

    func locationRanges(producing item: Int) throws -> [ClosedRange<Int>] {
        var ranges = [item...item]
        for instruction in instructions.reversed() {
            var predecessors: [Span] = []
            for output in ranges {
                let executed = try instruction.operation.predecessors(of: output)
                if let condition = instruction.condition {
                    if let input = condition.clip(executed, executes: true) {
                        predecessors.append(input)
                    }
                    // A skipped instruction leaves its input unchanged.
                    if let input = condition.clip(output, executes: false) {
                        predecessors.append(input)
                    }
                } else {
                    predecessors.append(executed)
                }
            }
            ranges = Self.merge(predecessors)
        }
        return ranges
    }

    private static func merge(_ ranges: [Span]) -> [Span] {
        var merged: [Span] = []
        for next in ranges.sorted(by: { $0.lowerBound < $1.lowerBound }) {
            if let last = merged.last,
               next.lowerBound <= last.upperBound || next.lowerBound - 1 == last.upperBound {
                merged[merged.count - 1] = last.lowerBound...max(last.upperBound, next.upperBound)
            } else {
                merged.append(next)
            }
        }
        return merged
    }

    private static func checked(_ result: (partialValue: Int, overflow: Bool)) throws -> Int {
        guard !result.overflow else { throw InputError.integerOverflow }
        return result.partialValue
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day11/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day11(input: input)
            print("Day 11 — Sprawling Warehouse")
            print("Part 1: \(try day.part1())")
            print("Part 2: \(try day.part2())")
        } catch {
            fputs("Day 11 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
