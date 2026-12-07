import Foundation

struct Day07 {
    struct Point: Equatable, CustomStringConvertible {
        let x: Int
        let y: Int

        var description: String { "\(x),\(y)" }
    }

    private enum InputError: LocalizedError {
        case invalidInstruction(Substring)
        case inconsistentInstructions
        case undeterminedLocation(Substring)
        case nonIntegerCoordinates(Substring)
        case integerOverflow

        var errorDescription: String? {
            switch self {
            case .invalidInstruction(let line): return "Invalid location instruction: \(line)"
            case .inconsistentInstructions: return "The location instructions contradict one another."
            case .undeterminedLocation(let name): return "The instructions do not uniquely locate \(name)."
            case .nonIntegerCoordinates(let name): return "\(name) does not have integer coordinates."
            case .integerOverflow: return "An equation exceeds the integer range."
            }
        }
    }

    private struct Equation {
        var coefficients: [Substring: Int]
        var constant: Point

        init(line: Substring) throws {
            let words = line.split(whereSeparator: \.isWhitespace)
            guard words.count >= 4, words[1] == "is" else {
                throw InputError.invalidInstruction(line)
            }
            var terms = [words[0]: 1]
            switch words.count {
            case 4 where words[2] == "at":
                constant = try Self.parsePoint(words[3], line: line)
            case 5 where words[3] == "from":
                terms[words[4], default: 0] -= 1
                constant = try Self.parsePoint(words[2], line: line)
            case 6 where words[2] == "between" && words[4] == "and":
                terms[words[0]] = 2
                terms[words[3], default: 0] -= 1
                terms[words[5], default: 0] -= 1
                constant = Point(x: 0, y: 0)
            default:
                throw InputError.invalidInstruction(line)
            }
            coefficients = terms.filter { $0.value != 0 }
        }

        private static func parsePoint(_ text: Substring, line: Substring) throws -> Point {
            let coordinates = text.split(separator: ",", omittingEmptySubsequences: false)
            guard coordinates.count == 2, let x = Int(coordinates[0]), let y = Int(coordinates[1]) else {
                throw InputError.invalidInstruction(line)
            }
            return Point(x: x, y: y)
        }

        mutating func eliminate(
            _ pivot: Substring, using other: Equation, coefficient: Int, otherCoefficient: Int
        ) throws {
            let commonFactor = try Self.factor(Self.gcd(coefficient.magnitude, otherCoefficient.magnitude))
            let scale = otherCoefficient / commonFactor
            let otherScale = coefficient / commonFactor

            var terms: [Substring: Int] = [:]
            for name in coefficients.keys where name != pivot {
                let value = try Self.difference(coefficients[name, default: 0], other.coefficients[name, default: 0],
                                                scale: scale, otherScale: otherScale)
                if value != 0 { terms[name] = value }
            }
            for (name, value) in other.coefficients where name != pivot && coefficients[name] == nil {
                terms[name] = try Self.difference(0, value, scale: scale, otherScale: otherScale)
            }
            let x = try Self.difference(constant.x, other.constant.x, scale: scale, otherScale: otherScale)
            let y = try Self.difference(constant.y, other.constant.y, scale: scale, otherScale: otherScale)

            // Divide the whole equation by any common factor to keep the rows small.
            let common = terms.values.reduce(Self.gcd(x.magnitude, y.magnitude)) {
                Self.gcd($0, $1.magnitude)
            }
            let divisor = try Self.factor(max(1, common))
            coefficients = terms.mapValues { $0 / divisor }
            constant = Point(x: x / divisor, y: y / divisor)
        }

        private static func gcd(_ first: UInt, _ second: UInt) -> UInt {
            var a = first
            var b = second
            while b != 0 { (a, b) = (b, a % b) }
            return a
        }

        private static func factor(_ magnitude: UInt) throws -> Int {
            guard let factor = Int(exactly: magnitude) else { throw InputError.integerOverflow }
            return factor
        }

        private static func difference(_ a: Int, _ b: Int, scale: Int, otherScale: Int) throws -> Int {
            let left = a.multipliedReportingOverflow(by: scale)
            let right = b.multipliedReportingOverflow(by: otherScale)
            guard !left.overflow, !right.overflow else { throw InputError.integerOverflow }
            let result = left.partialValue.subtractingReportingOverflow(right.partialValue)
            guard !result.overflow else { throw InputError.integerOverflow }
            return result.partialValue
        }
    }

    private let equations: [Equation]

    init(input: String) throws {
        equations = try input.split(whereSeparator: \.isNewline).map(Equation.init(line:))
    }

    /// O(M × N²) worst-case time and O(M + N²) space for M clues and N names.
    func part1() throws -> Point { try locate("SHOVEL") }

    /// O(M × N²) worst-case time and O(M + N²) space for M clues and N names.
    func part2() throws -> Point { try locate("X") }

    private func locate(_ target: Substring) throws -> Point {
        var pivots: [Substring: Equation] = [:]
        for original in equations {
            var row = original
            while !row.coefficients.isEmpty {
                // Put the target last, so its pivot row can only contain that name.
                let pivot = row.coefficients.keys.lazy.filter { $0 != target }.min() ?? target
                guard let previous = pivots[pivot] else {
                    pivots[pivot] = row
                    break
                }
                try row.eliminate(pivot, using: previous, coefficient: row.coefficients[pivot, default: 0],
                                  otherCoefficient: previous.coefficients[pivot, default: 0])
            }
            if row.coefficients.isEmpty, row.constant != Point(x: 0, y: 0) {
                throw InputError.inconsistentInstructions
            }
        }

        guard let row = pivots[target], let coefficient = row.coefficients[target] else {
            throw InputError.undeterminedLocation(target)
        }
        let x = row.constant.x.dividedReportingOverflow(by: coefficient)
        let y = row.constant.y.dividedReportingOverflow(by: coefficient)
        guard !x.overflow, !y.overflow else { throw InputError.integerOverflow }
        guard row.constant.x.isMultiple(of: coefficient), row.constant.y.isMultiple(of: coefficient) else {
            throw InputError.nonIntegerCoordinates(target)
        }
        return Point(x: x.partialValue, y: y.partialValue)
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day07/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day07(input: input)
            print("Day 07 — Lava Flows")
            print("Part 1: \(try day.part1())")
            print("Part 2: \(try day.part2())")
        } catch {
            fputs("Day 07 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
