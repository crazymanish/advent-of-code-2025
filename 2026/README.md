# Advent of Code 2026 🎄

Swift solutions for [Advent of Code 2026](https://adventofcode.com/2026).

## Progress

| Day | Title | Part 1 | Part 2 | Solution | Tests |
| --- | --- | --- | --- | --- | --- |
| [01](https://adventofcode.com/2026/day/1) | Dusty Shed | Solved | Solved | [Swift](Sources/Day01/Day01.swift) | [Tests](Tests/Day01Tests/Day01Tests.swift) |
| 02 | Pending | Pending | Pending | [Starter](Sources/Day02/Day02.swift) | — |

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

## Day 2 · Getting ready

When Day 2 opens, paste the Part 1 prompt (including its example) into the
Codex chat and attach or paste your full input. Once you submit Part 1,
paste the Part 2 prompt in the same chat and reuse the same input.

The workflow is to give you each answer first so you can submit it. After
you confirm both submissions, finish the Swift solution, add example tests,
and write the walkthrough. The Day 2 starter runs with `swift run Day02`.

## Getting started

From this directory:

```bash
swift build
swift run Day01
swift test
```

Run Day 1 from this directory. It reads your puzzle input from
`Sources/Day01/input.txt` and reports an error if the file is missing or
cannot be read.
For each subsequent day, add a source directory, an executable target in
`Package.swift`, and a corresponding test target. Document time and space
complexity for both parts as you solve them.

The 2025 package remains at the repository root; run its commands from there.
