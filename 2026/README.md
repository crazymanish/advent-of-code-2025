# Advent of Code 2026 🎄

Swift solutions for [Advent of Code 2026](https://adventofcode.com/2026).

## Progress

| Day | Title | Part 1 | Part 2 | Solution | Tests |
| --- | --- | --- | --- | --- | --- |
| [01](https://adventofcode.com/2026/day/1) | Dusty Shed | Solved | Solved | [Swift](Sources/Day01/Day01.swift) | [Tests](Tests/Day01Tests/Day01Tests.swift) |
| [02](https://adventofcode.com/2026/day/2) | Fulminating Farmland | Solved | Solved | [Swift](Sources/Day02/Day02.swift) | [Tests](Tests/Day02Tests/Day02Tests.swift) |
| 03 | Pending | Pending | Pending | [Starter](Sources/Day03/Day03.swift) | — |

## Day 1 · Dusty Shed

Both parts start by making a tally for each container ID. Every time an ID
appears in the list, add one to its count. The count tells you which IDs to
pick. The final multiplication uses the IDs themselves.

- **Part 1** picks the three IDs with the highest counts. The example
  gives `57 × 43 × 76 = 186276`.
- **Part 2** picks the three IDs with the lowest counts. The example
  gives `55 × 45 × 78 = 193050`.

For example, ID `55` appears once and ID `45` appears twice. Sorting the
tallies from smallest to largest puts them first for Part 2, followed by
`78`, which appears three times. Part 1 sorts in the opposite direction.

Each part takes O(n + k log k) time and O(n + k) extra space, where n is the
input length and k is the number of distinct IDs. Reading the IDs takes O(n)
time, and sorting the k tallies takes O(k log k) time.

## Day 2 · Fulminating Farmland

The waypoints repeat in the order `roygbv`. To find the distance to the
next waypoint of a given color, count forward around that cycle. Going to
the same color takes a full lap of six steps.

- **Part 1** follows the instructions in order and adds up each move. For
  `obbvb`, the moves are `1 + 3 + 6 + 1 + 5 = 16`.
- **Part 2** counts the available instructions by color. Staying on the
  current color gives the longest move, so the robot uses up that color
  first. When it runs out, the color immediately behind it would take five
  steps to reach, the next one behind takes four, and so on. Starting at
  red, that means using the colors in order `rvbgyo`, skipping any with no
  instructions left. For `rybryb`, this gives `rrbbyy` and
  `6 + 6 + 4 + 6 + 4 + 6 = 32`.

Both parts take O(n) time and O(1) extra space for n input characters.
Part 1 keeps the current color and distance. Part 2 also keeps six counts.

## Getting started

From this directory:

```bash
swift build
swift run Day01
swift run Day02
swift test
```

Run each puzzle from this directory. It reads `input.txt` from its own
source directory and reports an error if the file cannot be read.
For each subsequent day, add a source directory, an executable target in
`Package.swift`, and a corresponding test target. Document time and space
complexity for both parts as you solve them.

The 2025 package remains at the repository root; run its commands from there.
