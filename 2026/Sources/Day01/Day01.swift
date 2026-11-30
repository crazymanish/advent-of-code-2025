import Foundation

func loadInput(at url: URL) throws -> String {
    try String(contentsOf: url, encoding: .utf8)
}

@main
struct Main {
    static func main() {
        let inputURL = URL(fileURLWithPath: "Sources/Day01/input.txt")
        do {
            _ = try loadInput(at: inputURL)
        } catch {
            fputs("Could not read Sources/Day01/input.txt: \(error.localizedDescription)\n", stderr)
            exit(EXIT_FAILURE)
        }
        print("Day 01: puzzle solution not implemented yet.")
    }
}
