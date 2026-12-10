import Foundation

struct Day10 {
    private enum InputError: LocalizedError {
        case invalidRegion
        case unsupportedLayout
        case noBroadcastSolution
        case resultOverflow

        var errorDescription: String? {
            switch self {
            case .invalidRegion: return "Expected a rectangular region with at least one robot."
            case .unsupportedLayout: return "Each robot needs a separate connected area with exactly one shelter."
            case .noBroadcastSolution: return "No broadcast sequence reaches all shelters."
            case .resultOverflow: return "The product of the region costs exceeds the integer range."
            }
        }
    }

    private struct Robot {
        let moves: [[Int]]
        let shelter: Int
        let shortestPath: Int

        func reverseMoves() -> [[[Int]]] {
            var reverse = Array(repeating: Array(repeating: [Int](), count: 4), count: moves.count)
            for (position, destinations) in moves.enumerated() {
                for (direction, destination) in destinations.enumerated() {
                    reverse[destination][direction].append(position)
                }
            }
            return reverse
        }
    }

    private struct Region {
        let robots: [Robot]

        init(rows: [[UInt8]]) throws {
            let width = rows[0].count
            let cells = rows.flatMap { $0 }
            let wall = UInt8(ascii: "#")
            let start = UInt8(ascii: "@")
            let shelter = UInt8(ascii: "S")
            guard width > 0, rows.allSatisfy({ $0.count == width }),
                  cells.allSatisfy({ $0 == wall || $0 == start || $0 == shelter || $0 == UInt8(ascii: ".") })
            else { throw InputError.invalidRegion }

            let directions = [(-1, 0), (0, 1), (1, 0), (0, -1)]
            var robots: [Robot] = []
            for origin in cells.indices where cells[origin] == start {
                var ids = [origin: 0]
                var positions = [origin]
                var distances = [0]
                var moves: [[Int]] = []
                var goal: Int?
                var head = 0
                while head < positions.count {
                    let position = positions[head]
                    let row = position / width
                    let column = position % width
                    if cells[position] == start, position != origin { throw InputError.unsupportedLayout }
                    if cells[position] == shelter {
                        guard goal == nil else { throw InputError.unsupportedLayout }
                        goal = head
                    }

                    var destinations: [Int] = []
                    for (dy, dx) in directions {
                        let y = row + dy
                        let x = column + dx
                        guard (0..<rows.count).contains(y), (0..<width).contains(x),
                              cells[y * width + x] != wall else {
                            destinations.append(head)
                            continue
                        }
                        let next = y * width + x
                        if let id = ids[next] {
                            destinations.append(id)
                        } else {
                            let id = positions.count
                            ids[next] = id
                            positions.append(next)
                            distances.append(distances[head] + 1)
                            destinations.append(id)
                        }
                    }
                    moves.append(destinations)
                    head += 1
                }
                guard let goal else { throw InputError.unsupportedLayout }
                robots.append(Robot(moves: moves, shelter: goal, shortestPath: distances[goal]))
            }
            guard !robots.isEmpty else { throw InputError.invalidRegion }
            self.robots = robots
        }

        func broadcastCost() throws -> Int {
            if robots.count == 1 { return robots[0].shortestPath }

            let reverse = robots.map { $0.reverseMoves() }
            var pairs: [PairDistances] = []
            for first in robots.indices {
                for second in (first + 1)..<robots.count {
                    pairs.append(PairDistances(
                        first: first,
                        second: second,
                        reverse: reverse,
                        shelters: (robots[first].shelter, robots[second].shelter)
                    ))
                }
            }

            func lowerBound(_ positions: [Int]) -> Int? {
                var bound = 0
                for pair in pairs {
                    let distance = pair.remaining(from: positions)
                    guard distance >= 0 else { return nil }
                    bound = max(bound, distance)
                }
                return bound
            }

            let start = Array(repeating: 0, count: robots.count)
            let goal = robots.map(\.shelter)
            guard let initialBound = lowerBound(start) else { throw InputError.noBroadcastSolution }
            if robots.count == 2 { return initialBound } // This pair is the whole region.

            var queue = SearchQueue()
            var best = [start: 0]
            queue.push(SearchState(positions: start, distance: 0, estimate: initialBound))
            while let current = queue.pop() {
                guard best[current.positions] == current.distance else { continue }
                if current.positions == goal { return current.distance }

                let distance = current.distance + 1
                for direction in 0..<4 {
                    let next = robots.indices.map { robots[$0].moves[current.positions[$0]][direction] }
                    guard distance < best[next, default: Int.max], let bound = lowerBound(next) else { continue }
                    best[next] = distance
                    queue.push(SearchState(positions: next, distance: distance, estimate: distance + bound))
                }
            }
            throw InputError.noBroadcastSolution
        }
    }

    private struct PairDistances {
        let first: Int
        let second: Int
        let stride: Int
        let distances: [Int]

        init(first: Int, second: Int, reverse: [[[[Int]]]], shelters: (Int, Int)) {
            self.first = first
            self.second = second
            let firstMoves = reverse[first]
            let secondMoves = reverse[second]
            let stride = secondMoves.count
            self.stride = stride
            var distances = Array(repeating: -1, count: firstMoves.count * stride)

            // Reverse search: both predecessors must use the same direction.
            let goal = shelters.0 * stride + shelters.1
            distances[goal] = 0
            var queue = [goal]
            var head = 0
            while head < queue.count {
                let state = queue[head]
                head += 1
                let firstPosition = state / stride
                let secondPosition = state % stride
                let distance = distances[state] + 1
                for direction in 0..<4 {
                    for a in firstMoves[firstPosition][direction] {
                        for b in secondMoves[secondPosition][direction] {
                            let previous = a * stride + b
                            if distances[previous] < 0 {
                                distances[previous] = distance
                                queue.append(previous)
                            }
                        }
                    }
                }
            }
            self.distances = distances
        }

        func remaining(from positions: [Int]) -> Int {
            distances[positions[first] * stride + positions[second]]
        }
    }

    private struct SearchState {
        let positions: [Int]
        let distance: Int
        let estimate: Int

        func precedes(_ other: SearchState) -> Bool {
            estimate == other.estimate ? distance > other.distance : estimate < other.estimate
        }
    }

    private struct SearchQueue {
        private var entries: [SearchState] = []

        mutating func push(_ state: SearchState) {
            entries.append(state)
            var child = entries.count - 1
            while child > 0 {
                let parent = (child - 1) / 2
                guard entries[child].precedes(entries[parent]) else { break }
                entries.swapAt(child, parent)
                child = parent
            }
        }

        mutating func pop() -> SearchState? {
            guard !entries.isEmpty else { return nil }
            entries.swapAt(0, entries.count - 1)
            let first = entries.removeLast()
            var parent = 0
            while 2 * parent + 1 < entries.count {
                let left = 2 * parent + 1
                let right = left + 1
                let child = right < entries.count && entries[right].precedes(entries[left]) ? right : left
                guard entries[child].precedes(entries[parent]) else { break }
                entries.swapAt(child, parent)
                parent = child
            }
            return first
        }
    }

    private let regions: [Region]

    init(input: String) throws {
        var regions: [Region] = []
        var rows: [[UInt8]] = []
        for line in input.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            if line.allSatisfy(\.isWhitespace) {
                if !rows.isEmpty {
                    regions.append(try Region(rows: rows))
                    rows.removeAll(keepingCapacity: true)
                }
            } else {
                rows.append(Array(line.utf8))
            }
        }
        if !rows.isEmpty { regions.append(try Region(rows: rows)) }
        guard !regions.isEmpty else { throw InputError.invalidRegion }
        self.regions = regions
    }

    /// O(C) time and space including preprocessing for C cells.
    func part1() throws -> Int {
        try regionProduct { region in
            region.robots.reduce(0) { $0 + $1.shortestPath }
        }
    }

    /// Per region, O(C + P + R × (K² + log R)) time and O(C + P + R × K)
    /// space for C cells, K robots, P pair states and R joint states.
    func part2() throws -> Int {
        try regionProduct { try $0.broadcastCost() }
    }

    private func regionProduct(cost: (Region) throws -> Int) throws -> Int {
        try regions.reduce(1) { product, region in
            let result = try product.multipliedReportingOverflow(by: cost(region))
            guard !result.overflow else { throw InputError.resultOverflow }
            return result.partialValue
        }
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day10/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day10(input: input)
            print("Day 10 — Icy Expanse")
            print("Part 1: \(try day.part1())")
            print("Part 2: \(try day.part2())")
        } catch {
            fputs("Day 10 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
