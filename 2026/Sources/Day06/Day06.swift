import Foundation

struct Day06 {
    struct Point: Hashable, CustomStringConvertible {
        let x: Int
        let y: Int

        var description: String { "\(x),\(y)" }
    }

    private enum InputError: LocalizedError {
        case invalidWire(Substring)
        case invalidGrid
        case unknownLight(Int)
        case invalidOrientation

        var errorDescription: String? {
            switch self {
            case .invalidWire(let line): return "Invalid wire listing: \(line)"
            case .invalidGrid: return "Expected a complete square grid with a single center."
            case .unknownLight(let id): return "Light \(id) is missing from the grid."
            case .invalidOrientation: return "The anchors must match exactly one grid orientation."
            }
        }
    }

    private let coordinates: [Int: Point]
    private let centerID: Int

    /// Reconstructs the grid in O(V + E) time and space for V lights and E wires.
    init(input: String) throws {
        var wires: [Int: Set<Int>] = [:]
        for line in input.split(whereSeparator: \.isNewline) {
            let fields = line.split(separator: "-", omittingEmptySubsequences: false)
            guard fields.count == 2, let from = Int(fields[0]) else {
                throw InputError.invalidWire(line)
            }
            for entry in fields[1].split(separator: ",", omittingEmptySubsequences: false) {
                guard let to = Int(entry), to != from else { throw InputError.invalidWire(line) }
                wires[from, default: []].insert(to)
                wires[to, default: []].insert(from)
            }
        }

        let side = Int(Double(wires.count).squareRoot())
        let span = side - 1
        let corners = wires.filter { $0.value.count == 2 }.map(\.key)
        guard side >= 3, !side.isMultiple(of: 2), side * side == wires.count,
              corners.count == 4, let origin = corners.first else {
            throw InputError.invalidGrid
        }
        let fromOrigin = Self.distances(from: origin, in: wires)
        guard let adjacent = corners.first(where: { fromOrigin[$0] == span }) else {
            throw InputError.invalidGrid
        }
        let fromAdjacent = Self.distances(from: adjacent, in: wires)

        var layout: [Int: Point] = [:]
        var occupied: Set<Point> = []
        var middle: Int?
        for id in wires.keys {
            guard let first = fromOrigin[id], let second = fromAdjacent[id] else {
                throw InputError.invalidGrid
            }
            // Distances from (0, 0) and (span, 0) are x+y and span-x+y.
            let twiceX = first - second + span
            let x = twiceX / 2
            let y = first - x
            let point = Point(x: x, y: y)
            guard twiceX.isMultiple(of: 2), (0...span).contains(x), (0...span).contains(y),
                  occupied.insert(point).inserted else {
                throw InputError.invalidGrid
            }
            layout[id] = point
            if x == span / 2, y == span / 2 { middle = id }
        }

        for (id, point) in layout {
            let expectedDegree = 2 + ((0 < point.x && point.x < span) ? 1 : 0)
                                   + ((0 < point.y && point.y < span) ? 1 : 0)
            guard let neighbors = wires[id], neighbors.count == expectedDegree,
                  neighbors.allSatisfy({ neighbor in
                      guard let other = layout[neighbor] else { return false }
                      return abs(other.x - point.x) + abs(other.y - point.y) == 1
                  }) else {
                throw InputError.invalidGrid
            }
        }

        guard let middle else { throw InputError.invalidGrid }
        coordinates = layout
        centerID = middle
    }

    /// O(1) time and extra space after reconstruction.
    func part1() -> Int { centerID }

    /// O(A) time for A anchors and O(1) extra space after reconstruction.
    func part2(
        anchors: [Int: Point] = [1: .init(x: 47, y: 30), 2: .init(x: 29, y: 59), 3: .init(x: 56, y: 35)],
        target: Int = 2026
    ) throws -> Point {
        guard let targetPoint = coordinates[target] else { throw InputError.unknownLight(target) }
        guard let reference = anchors.first else { throw InputError.invalidOrientation }
        for id in anchors.keys where coordinates[id] == nil {
            throw InputError.unknownLight(id)
        }
        guard let referencePoint = coordinates[reference.key] else {
            throw InputError.unknownLight(reference.key)
        }

        var result: Point?
        for swapAxes in [false, true] {
            for xSign in [-1, 1] {
                for ySign in [-1, 1] {
                    func place(_ point: Point) -> Point {
                        let dx = point.x - referencePoint.x
                        let dy = point.y - referencePoint.y
                        return Point(
                            x: reference.value.x + xSign * (swapAxes ? dy : dx),
                            y: reference.value.y + ySign * (swapAxes ? dx : dy)
                        )
                    }

                    if anchors.allSatisfy({ id, expected in coordinates[id].map(place) == expected }) {
                        guard result == nil else { throw InputError.invalidOrientation }
                        result = place(targetPoint)
                    }
                }
            }
        }
        guard let result else { throw InputError.invalidOrientation }
        return result
    }

    private static func distances(from start: Int, in wires: [Int: Set<Int>]) -> [Int: Int] {
        var distances = [start: 0]
        var queue = [(id: start, distance: 0)]
        var head = 0
        while head < queue.count {
            let (id, distance) = queue[head]
            head += 1
            for neighbor in wires[id] ?? [] where distances[neighbor] == nil {
                distances[neighbor] = distance + 1
                queue.append((neighbor, distance + 1))
            }
        }
        return distances
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day06/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day06(input: input)
            print("Day 06 — Obscured Airfield")
            print("Part 1: \(day.part1())")
            print("Part 2: \(try day.part2())")
        } catch {
            fputs("Day 06 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
