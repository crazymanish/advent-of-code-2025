import Foundation

struct Day09 {
    private typealias Domain = UInt16

    private enum Direction: Int, CaseIterable {
        case up = 0, right, down, left

        var opposite: Direction {
            switch self {
            case .up: return .down
            case .right: return .left
            case .down: return .up
            case .left: return .right
            }
        }
    }

    private enum BoardError: LocalizedError {
        case invalidBoard
        case incompatibleTraces
        case noSingleLoop

        var errorDescription: String? {
            switch self {
            case .invalidBoard: return "Expected a rectangular board of traces and obstructions."
            case .incompatibleTraces: return "The board contains incompatible traces."
            case .noSingleLoop: return "The traces cannot form one closed loop."
            }
        }
    }

    // Bits in a shape mask are up, right, down, and left. A domain then
    // uses one bit per shape mask to represent the remaining choices.
    private static let traces: [(tile: Character, mask: Int, time: Int)] = [
        ("|", 0b0101, 2), ("-", 0b1010, 3), ("F", 0b0110, 5),
        ("7", 0b1100, 7), ("L", 0b0011, 11), ("J", 0b1001, 13)
    ]
    private static let obstruction: Domain = 1 << 0
    private static let allTraces = traces.reduce(Domain(0)) { $0 | (1 << $1.mask) }
    private static let tileDomains = Dictionary(uniqueKeysWithValues: traces.map {
        ($0.tile, Domain(1) << $0.mask)
    })
    private static let baseTimes = Dictionary(uniqueKeysWithValues: traces.map {
        (Domain(1) << $0.mask, $0.time)
    })
    private static let connects = Direction.allCases.map { direction in
        traces.reduce(Domain(0)) { domain, trace in
            trace.mask & (1 << direction.rawValue) != 0 ? domain | (1 << trace.mask) : domain
        }
    }

    private let width: Int
    private let initial: [Domain]
    private let traceCells: [Int]

    init(input: String) throws {
        let rows = input.split(whereSeparator: \.isNewline)
        guard let width = rows.first?.count, width > 0 else { throw BoardError.invalidBoard }
        var domains: [Domain] = []
        for row in rows {
            guard row.count == width else { throw BoardError.invalidBoard }
            for tile in row {
                switch tile {
                case "#": domains.append(Self.obstruction)
                case ".": domains.append(Self.allTraces)
                default:
                    guard let domain = Self.tileDomains[tile] else { throw BoardError.invalidBoard }
                    domains.append(domain)
                }
            }
        }
        self.width = width
        initial = domains
        traceCells = domains.indices.filter { domains[$0] != Self.obstruction }
    }

    /// O(N) time and space for N cells, since each cell loses at most six shapes.
    func part1() throws -> Int {
        var domains = initial
        guard propagate(&domains, startingAt: traceCells) else { throw BoardError.incompatibleTraces }
        return printTime(domains)
    }

    /// O(6^B × N² log N) worst-case time and O((B + 1) × N) space,
    /// where B is the number of cells still ambiguous after local propagation.
    func part2() throws -> Int {
        guard !traceCells.isEmpty, let repaired = repair(initial, startingAt: traceCells) else {
            throw BoardError.noSingleLoop
        }
        return printTime(repaired)
    }

    private func neighbor(of cell: Int, toward direction: Direction) -> Int? {
        let next: Int
        switch direction {
        case .up:
            guard cell >= width else { return nil }
            next = cell - width
        case .right:
            guard cell % width < width - 1 else { return nil }
            next = cell + 1
        case .down:
            guard cell < initial.count - width else { return nil }
            next = cell + width
        case .left:
            guard cell % width > 0 else { return nil }
            next = cell - 1
        }
        return initial[next] == Self.obstruction ? nil : next
    }

    private func affectedCells(near cell: Int) -> [Int] {
        [cell] + Direction.allCases.compactMap { neighbor(of: cell, toward: $0) }
    }

    private func propagate(_ domains: inout [Domain], startingAt cells: [Int]) -> Bool {
        var pending = cells
        while let cell = pending.popLast() {
            var choices = domains[cell]
            for direction in Direction.allCases {
                let other = neighbor(of: cell, toward: direction).map { domains[$0] } ?? Self.obstruction
                let facing = Self.connects[direction.opposite.rawValue]
                let toward = Self.connects[direction.rawValue]
                if other & facing == 0 { choices &= ~toward }
                if other & ~facing == 0 { choices &= toward }
            }
            guard choices != 0 else { return false }
            if choices != domains[cell] {
                domains[cell] = choices
                for direction in Direction.allCases {
                    if let next = neighbor(of: cell, toward: direction) { pending.append(next) }
                }
            }
        }
        return true
    }

    private func repair(_ candidates: [Domain], startingAt cells: [Int]) -> [Domain]? {
        var domains = candidates
        var pending = cells
        while true {
            guard propagate(&domains, startingAt: pending),
                  let changed = removePrematureClosures(&domains) else { return nil }
            if changed.isEmpty { break }
            pending = changed
        }

        let pivot = traceCells.lazy.filter { domains[$0].nonzeroBitCount > 1 }.min {
            domains[$0].nonzeroBitCount < domains[$1].nonzeroBitCount
        }
        guard let pivot else { return domains }
        let affected = affectedCells(near: pivot)
        for trace in Self.traces {
            let choice = Domain(1) << trace.mask
            guard domains[pivot] & choice != 0 else { continue }
            var trial = domains
            trial[pivot] = choice
            if let repaired = repair(trial, startingAt: affected) { return repaired }
        }
        return nil
    }

    private func removePrematureClosures(_ domains: inout [Domain]) -> [Int]? {
        var paths = TracePaths(count: domains.count)
        // Check each undirected edge once. An agreed edge is forced if
        // every remaining shape at either endpoint uses it.
        for cell in traceCells {
            for direction in [Direction.right, .down] {
                guard let next = neighbor(of: cell, toward: direction),
                      domains[cell] & ~Self.connects[direction.rawValue] == 0 else { continue }
                let first = paths.root(of: cell)
                let second = paths.root(of: next)
                if first != second {
                    paths.join(first, second)
                } else if paths.size(ofRoot: first) != traceCells.count {
                    return nil
                }
            }
        }

        var changed: [Int] = []
        for cell in traceCells {
            let root = paths.root(of: cell)
            guard paths.size(ofRoot: root) < traceCells.count else { continue }
            for direction in [Direction.right, .down] {
                let toward = Self.connects[direction.rawValue]
                guard let next = neighbor(of: cell, toward: direction),
                      domains[cell] & toward != 0, domains[cell] & ~toward != 0,
                      paths.root(of: next) == root else { continue }
                // This optional edge would close the current path too soon.
                domains[cell] &= ~toward
                domains[next] &= ~Self.connects[direction.opposite.rawValue]
                guard domains[cell] != 0, domains[next] != 0 else { return nil }
                changed.append(contentsOf: affectedCells(near: cell))
                changed.append(contentsOf: affectedCells(near: next))
            }
        }
        return changed
    }

    private func printTime(_ domains: [Domain]) -> Int {
        traceCells.reduce(0) { total, cell in
            guard let base = Self.baseTimes[domains[cell]] else { return total }
            return total + base * (1 + cell / width + 1_000 * (cell % width))
        }
    }

    private struct TracePaths {
        private var parents: [Int]
        private var sizes: [Int]

        init(count: Int) {
            parents = Array(0..<count)
            sizes = Array(repeating: 1, count: count)
        }

        mutating func root(of cell: Int) -> Int {
            var root = cell
            while root != parents[root] {
                parents[root] = parents[parents[root]]
                root = parents[root]
            }
            return root
        }

        func size(ofRoot root: Int) -> Int { sizes[root] }

        mutating func join(_ first: Int, _ second: Int) {
            let (large, small) = sizes[first] >= sizes[second] ? (first, second) : (second, first)
            parents[small] = large
            sizes[large] += sizes[small]
        }
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day09/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day09(input: input)
            print("Day 09 — Soft Serve Machine")
            print("Part 1: \(try day.part1())")
            print("Part 2: \(try day.part2())")
        } catch {
            fputs("Day 09 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
