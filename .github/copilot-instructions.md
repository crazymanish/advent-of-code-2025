# Copilot Instructions for Advent of Code 2025

The 2026 event lives in the separate `2026/` Swift package. Apply the same
per-day conventions there, without changing the existing 2025 targets.

## Project Overview
Swift-based solutions for [Advent of Code 2025](https://adventofcode.com/2025). Each day's puzzle has two parts with shared input.

## Project Structure
```
AdventOfCode2025/
├── Sources/
│   ├── Day01/          # Each day in separate module
│   │   ├── Day01.swift # Solution implementation
│   │   └── input.txt   # Puzzle input
│   └── Utilities/      # Shared helpers (parsing, grid, etc.)
├── Tests/              # Unit tests per day
└── Package.swift
```

## Solution Pattern
Each day should follow this structure:
```swift
struct Day01 {
    let input: String

    func part1() -> Int {
        // Parse input and solve part 1
    }

    func part2() -> Int {
        // Parse input and solve part 2
    }
}
```

## Common Patterns
- **Input parsing**: Read from `input.txt`, split by newlines with `.components(separatedBy: "\n")`
- **Grid problems**: Use `[[Character]]` or custom `Point` struct with `x, y` coordinates
- **Graph traversal**: BFS with `Set<State>` for visited tracking, use `Deque` for queue
- **Memoization**: Use `@MainActor` dictionary cache or pass cache as inout parameter

## Build & Run
```bash
swift build           # Build project
swift run Day01       # Run specific day
swift test            # Run all tests
```

## Puzzle workflow
- For each part, compute the answer from the user's input and lead with the number they can submit. Use a quick check against the puzzle example when available.
- Give Part 1 first so the user can submit it and unlock Part 2. Once the Part 2 prompt is available, compute and share that answer the same way.
- After the user confirms both answers are submitted, finish and polish the Swift solution, add example tests for both parts, and document time and space complexity.
- In that same follow-up, add a plain-language explanation to the year's README covering the shared approach, what changes in Part 2, and how the approach works on the puzzle example.
- Update the README progress table with each part's status and links to the solution and tests. Use only example results in the walkthrough and keep personal puzzle answers out of the README.

## Git workflow
- When asked to commit a day's solution, review the staged and unstaged changes, run the day's tests, and commit only the relevant solution, tests, and documentation. Include repository instruction changes when requested.
- Track each day's `input.txt` alongside the solution, following the 2025 convention. Keep the input in a separate commit so the solution can be pushed independently.
- When asked to push, verify the remote, branch, and commits being sent. The usual destination for this repository is `origin/main` on `crazymanish/advent-of-code-2025`.
- Push a personal input commit only when the user explicitly authorizes sending that input to the destination. If authorization is missing or the push is blocked, push the authorized solution changes when possible and report the input commit's local status.
- After a commit or push, report the commit hash and verify the resulting branch status.

## Conventions
- Keep solutions self-contained per day; extract to `Utilities/` only when reused 3+ times
- Prefer `Int` over other numeric types unless puzzle requires otherwise
- Use descriptive variable names even for quick solutions

## Input Handling
- Store puzzle input in `input.txt` per day directory
- Parse lazily if input is large; use `String.SubSequence` to avoid copies
