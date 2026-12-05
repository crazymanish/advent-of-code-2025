import Foundation

struct Day05 {
    private enum InputError: LocalizedError {
        case invalidButton(Substring)
        case integerOverflow

        var errorDescription: String? {
            switch self {
            case .invalidButton(let token): return "Invalid microwave button: \(token)"
            case .integerOverflow: return "A display value or the sum exceeds the integer range."
            }
        }
    }

    private enum Button {
        case append(Substring)
        case multiply(Int)
        case divide(Int)
        case replace(String, String)
        case octal
        case backspace

        init(token: Substring) throws {
            guard token.first == "[", token.last == "]", token.count >= 3 else {
                throw InputError.invalidButton(token)
            }
            let label = token.dropFirst().dropLast()

            switch label {
            case "oct": self = .octal
            case "bksp": self = .backspace
            default:
                if label.first == "*", let factor = Int(label.dropFirst()), factor >= 0 {
                    self = .multiply(factor)
                } else if label.first == "/", let divisor = Int(label.dropFirst()), divisor > 0 {
                    self = .divide(divisor)
                } else if Self.isDecimal(label) {
                    self = .append(label)
                } else {
                    let digits = label.components(separatedBy: "->")
                    guard digits.count == 2,
                          digits.allSatisfy({ $0.count == 1 && Self.isDecimal($0[...]) }) else {
                        throw InputError.invalidButton(token)
                    }
                    self = .replace(digits[0], digits[1])
                }
            }
        }

        private static func isDecimal(_ text: Substring) -> Bool {
            !text.isEmpty && text.utf8.allSatisfy { (48...57).contains($0) }
        }

        func apply(to value: Int) -> Int? {
            switch self {
            case .append(let digits):
                return Int(String(value) + digits)
            case .multiply(let factor):
                let result = value.multipliedReportingOverflow(by: factor)
                return result.overflow ? nil : result.partialValue
            case .divide(let divisor):
                return value / divisor
            case .replace(let digit, let replacement):
                return Int(String(value).replacingOccurrences(of: digit, with: replacement))
            case .octal:
                return Int(String(value, radix: 8))
            case .backspace:
                return value / 10
            }
        }
    }

    private let buttons: [Button]

    init(input: String) throws {
        buttons = try input.split(whereSeparator: \.isWhitespace).map(Button.init(token:))
    }

    /// O(S × B × D) time and O(S + D) extra space after parsing.
    /// S is the number of reachable displays, B is the button count, and D
    /// bounds the number of digits inspected by a single operation.
    func part1() throws -> Int {
        try reachableSum(maxPresses: 3, displayLimit: nil)
    }

    /// O(S × B × D) time and O(S + D) extra space after parsing.
    /// The four-digit limit caps S at 10,000.
    func part2() throws -> Int {
        try reachableSum(maxPresses: nil, displayLimit: 9_999)
    }

    private func reachableSum(maxPresses: Int?, displayLimit: Int?) throws -> Int {
        var visited: Set<Int> = [0]
        var frontier = [0]
        var presses = 0
        while !frontier.isEmpty {
            if let maxPresses, presses == maxPresses { break }

            var nextFrontier: [Int] = []
            for value in frontier {
                for button in buttons {
                    guard let next = button.apply(to: value) else {
                        if displayLimit != nil { continue }
                        throw InputError.integerOverflow
                    }
                    if let displayLimit, next > displayLimit { continue }
                    if visited.insert(next).inserted {
                        nextFrontier.append(next)
                    }
                }
            }
            frontier = nextFrontier
            presses += 1
        }

        return try visited.reduce(0) { total, value in
            let result = total.addingReportingOverflow(value)
            guard !result.overflow else { throw InputError.integerOverflow }
            return result.partialValue
        }
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day05/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day05(input: input)
            print("Day 05 — Rhythmic Factory")
            print("Part 1: \(try day.part1())")
            print("Part 2: \(try day.part2())")
        } catch {
            fputs("Day 05 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
