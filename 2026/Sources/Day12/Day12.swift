import Foundation

struct Day12 {
    private enum WorkshopError: LocalizedError {
        case invalidSchematic
        case noRoute
        case overflow

        var errorDescription: String? {
            switch self {
            case .invalidSchematic: return "Expected square room diagrams and one doorway per side of each mundane room."
            case .noRoute: return "No route connects the left and right sides of the workshop."
            case .overflow: return "The expanded workshop exceeds the supported integer range."
            }
        }
    }

    private enum Side: CaseIterable {
        case left, top, right, bottom
    }

    private struct Port: Hashable {
        let side: Side
        let offset: Int
    }

    private struct Door: Hashable {
        let tile: Int
        let port: Port
    }

    private struct Connection {
        let first: Port
        let second: Port
        let distance: Int
    }

    private struct Room {
        let recursive: [[UInt8]]
        let mundane: [[UInt8]]
    }

    private let rooms: [UInt8: Room]

    init(input: String) throws {
        var diagrams: [UInt8: [[UInt8]]] = [:]
        var current: UInt8?
        for line in input.split(whereSeparator: \.isNewline) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }
            if trimmed.hasPrefix("Room \""), trimmed.hasSuffix("\":") {
                let label = trimmed.dropFirst(6).dropLast(2).utf8
                guard label.count == 1, let name = label.first, diagrams[name] == nil else {
                    throw WorkshopError.invalidSchematic
                }
                current = name
                diagrams[name] = []
            } else {
                guard let current else { throw WorkshopError.invalidSchematic }
                diagrams[current, default: []].append(Array(trimmed.utf8))
            }
        }

        let root = UInt8(ascii: "T")
        guard let recursiveSize = diagrams[root]?.first?.count, recursiveSize > 0 else {
            throw WorkshopError.invalidSchematic
        }
        var rooms: [UInt8: Room] = [:]
        var mundaneSize: Int?
        for (name, rows) in diagrams {
            let recursive = Array(rows.prefix(recursiveSize))
            let mundane = Array(rows.dropFirst(recursiveSize))
            guard recursive.count == recursiveSize, !mundane.isEmpty,
                  mundaneSize == nil || mundaneSize == mundane.count,
                  recursive.allSatisfy({ row in
                      row.count == recursiveSize && row.allSatisfy { diagrams[$0] != nil }
                  }),
                  mundane.allSatisfy({ row in
                      row.count == mundane.count && row.allSatisfy { $0 == UInt8(ascii: ".") || $0 == UInt8(ascii: "#") }
                  }) else {
                throw WorkshopError.invalidSchematic
            }
            mundaneSize = mundane.count
            rooms[name] = Room(recursive: recursive, mundane: mundane)
        }
        self.rooms = rooms
    }

    /// Per room and level, O(B × (V + E) log(V + 1)) time for B boundary
    /// doors, V graph nodes and E edges, plus O(V + E + B²) space.
    func part1() throws -> Int {
        try shortestPath(recursiveExpansions: 8)
    }

    func shortestPath(recursiveExpansions: Int) throws -> Int {
        guard recursiveExpansions >= 0, let root = rooms[UInt8(ascii: "T")] else {
            throw WorkshopError.invalidSchematic
        }
        var width = root.mundane.count
        var summaries = try rooms.mapValues { try Self.summarizeMundane($0.mundane) }
        for _ in 0..<recursiveExpansions {
            let childSummaries = summaries
            summaries = try rooms.mapValues { room in
                try Self.combine(room.recursive, children: childSummaries, childWidth: width)
            }
            width = try Self.expandedWidth(width, tileCount: root.recursive.count)
        }

        let workshop = try Self.combine(root.recursive, children: summaries, childWidth: width)
        let distance = workshop.lazy.filter {
            ($0.first.side == .left && $0.second.side == .right) ||
            ($0.first.side == .right && $0.second.side == .left)
        }.map(\.distance).min()
        guard let distance else { throw WorkshopError.noRoute }
        return distance
    }

    private static func summarizeMundane(_ grid: [[UInt8]]) throws -> [Connection] {
        let width = grid.count
        let open = UInt8(ascii: ".")
        var graph = DoorwayGraph(nodeCount: width * width)
        for row in 0..<width {
            for column in 0..<width where grid[row][column] == open {
                let cell = row * width + column
                if column + 1 < width, grid[row][column + 1] == open {
                    graph.connect(cell, cell + 1, distance: 1)
                }
                if row + 1 < width, grid[row + 1][column] == open {
                    graph.connect(cell, cell + width, distance: 1)
                }
            }
        }
        var boundary: [(port: Port, node: Int)] = []
        for side in Side.allCases {
            var doors = 0
            for offset in 0..<width {
                let row: Int
                let column: Int
                switch side {
                case .left: (row, column) = (offset, 0)
                case .top: (row, column) = (0, offset)
                case .right: (row, column) = (offset, width - 1)
                case .bottom: (row, column) = (width - 1, offset)
                }
                if grid[row][column] == open {
                    doors += 1
                    boundary.append((Port(side: side, offset: offset), row * width + column))
                }
            }
            guard doors == 1 else { throw WorkshopError.invalidSchematic }
        }
        return try graph.summarize(boundary)
    }

    private static func combine(
        _ grid: [[UInt8]], children: [UInt8: [Connection]], childWidth: Int
    ) throws -> [Connection] {
        let width = grid.count
        _ = try expandedWidth(childWidth, tileCount: width)
        var graph = DoorwayGraph()
        var nodes: [Door: Int] = [:]

        func node(for door: Door) -> Int {
            if let existing = nodes[door] { return existing }
            let node = graph.addNode()
            nodes[door] = node
            return node
        }

        for (row, names) in grid.enumerated() {
            for (column, name) in names.enumerated() {
                guard let connections = children[name] else { throw WorkshopError.invalidSchematic }
                let tile = row * width + column
                for connection in connections {
                    let first = node(for: Door(tile: tile, port: connection.first))
                    let second = node(for: Door(tile: tile, port: connection.second))
                    graph.connect(first, second, distance: connection.distance)
                }
            }
        }

        var boundary: [(port: Port, node: Int)] = []
        for (door, node) in nodes {
            let row = door.tile / width
            let column = door.tile % width
            let offset = door.port.offset
            var neighbor: Door?
            switch door.port.side {
            case .left where column == 0:
                boundary.append((Port(side: .left, offset: row * childWidth + offset), node))
            case .right where column == width - 1:
                boundary.append((Port(side: .right, offset: row * childWidth + offset), node))
            case .top where row == 0:
                boundary.append((Port(side: .top, offset: column * childWidth + offset), node))
            case .bottom where row == width - 1:
                boundary.append((Port(side: .bottom, offset: column * childWidth + offset), node))
            case .right:
                neighbor = Door(tile: door.tile + 1, port: Port(side: .left, offset: offset))
            case .bottom:
                neighbor = Door(tile: door.tile + width, port: Port(side: .top, offset: offset))
            default:
                break
            }
            if let neighbor, let other = nodes[neighbor] {
                graph.connect(node, other, distance: 1)
            }
        }
        return try graph.summarize(boundary)
    }

    private static func expandedWidth(_ childWidth: Int, tileCount: Int) throws -> Int {
        let result = childWidth.multipliedReportingOverflow(by: tileCount)
        guard !result.overflow else { throw WorkshopError.overflow }
        return result.partialValue
    }

    private struct DoorwayGraph {
        private struct Edge {
            let node: Int
            let distance: Int
        }

        private var edges: [[Edge]]

        init(nodeCount: Int = 0) {
            edges = Array(repeating: [], count: nodeCount)
        }

        mutating func addNode() -> Int {
            edges.append([])
            return edges.count - 1
        }

        mutating func connect(_ first: Int, _ second: Int, distance: Int) {
            edges[first].append(Edge(node: second, distance: distance))
            edges[second].append(Edge(node: first, distance: distance))
        }

        func summarize(_ boundary: [(port: Port, node: Int)]) throws -> [Connection] {
            // A doorway with no route to a distinct exterior doorway is a dead end.
            var connections: [Connection] = []
            for (index, start) in boundary.dropLast().enumerated() {
                let distances = try shortestDistances(from: start.node)
                for end in boundary.dropFirst(index + 1) {
                    if let distance = distances[end.node] {
                        connections.append(Connection(first: start.port, second: end.port, distance: distance))
                    }
                }
            }
            return connections
        }

        private func shortestDistances(from start: Int) throws -> [Int?] {
            var distances = Array<Int?>(repeating: nil, count: edges.count)
            var queue = DistanceQueue()
            distances[start] = 0
            queue.push(node: start, distance: 0)
            while let current = queue.pop() {
                guard distances[current.node] == current.distance else { continue }
                for edge in edges[current.node] {
                    let sum = current.distance.addingReportingOverflow(edge.distance)
                    guard !sum.overflow else { throw WorkshopError.overflow }
                    let distance = sum.partialValue
                    if let previous = distances[edge.node], previous <= distance { continue }
                    distances[edge.node] = distance
                    queue.push(node: edge.node, distance: distance)
                }
            }
            return distances
        }
    }

    private struct DistanceQueue {
        private var entries: [(node: Int, distance: Int)] = []

        mutating func push(node: Int, distance: Int) {
            entries.append((node, distance))
            var child = entries.count - 1
            while child > 0 {
                let parent = (child - 1) / 2
                guard entries[child].distance < entries[parent].distance else { break }
                entries.swapAt(child, parent)
                child = parent
            }
        }

        mutating func pop() -> (node: Int, distance: Int)? {
            guard !entries.isEmpty else { return nil }
            entries.swapAt(0, entries.count - 1)
            let result = entries.removeLast()
            var parent = 0
            while 2 * parent + 1 < entries.count {
                let left = 2 * parent + 1
                let right = left + 1
                let child = right < entries.count && entries[right].distance < entries[left].distance ? right : left
                guard entries[child].distance < entries[parent].distance else { break }
                entries.swapAt(parent, child)
                parent = child
            }
            return result
        }
    }
}

@main
struct Main {
    static func main() {
        let inputPath = "Sources/Day12/input.txt"
        do {
            let input = try String(contentsOfFile: inputPath, encoding: .utf8)
            let day = try Day12(input: input)
            print("Day 12 — Santa’s Workshop")
            print("Part 1: \(try day.part1())")
            print("Part 2: complete (no separate answer)")
        } catch {
            fputs("Day 12 (\(inputPath)): \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
    }
}
