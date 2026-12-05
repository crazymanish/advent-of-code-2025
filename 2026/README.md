# Advent of Code 2026 🎄

Swift solutions for [Advent of Code 2026](https://adventofcode.com/2026).

## Progress

| Day | Title | Part 1 | Part 2 | Solution | Tests |
| --- | --- | --- | --- | --- | --- |
| [01](https://adventofcode.com/2026/day/1) | Dusty Shed | Solved | Solved | [Swift](Sources/Day01/Day01.swift) | [Tests](Tests/Day01Tests/Day01Tests.swift) |
| [02](https://adventofcode.com/2026/day/2) | Fulminating Farmland | Solved | Solved | [Swift](Sources/Day02/Day02.swift) | [Tests](Tests/Day02Tests/Day02Tests.swift) |
| [03](https://adventofcode.com/2026/day/3) | Foggy Forest | Solved | Solved | [Swift](Sources/Day03/Day03.swift) | [Tests](Tests/Day03Tests/Day03Tests.swift) |
| [04](https://adventofcode.com/2026/day/4) | Perilous Pier | Solved | Solved | [Swift](Sources/Day04/Day04.swift) | [Tests](Tests/Day04Tests/Day04Tests.swift) |
| [05](https://adventofcode.com/2026/day/5) | Rhythmic Factory | Solved | Solved | [Swift](Sources/Day05/Day05.swift) | [Tests](Tests/Day05Tests/Day05Tests.swift) |
| 06 | Pending | Pending | Pending | [Starter](Sources/Day06/Day06.swift) | — |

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

## Day 3 · Foggy Forest

Both parts store the tree coordinates in a set. That makes it quick to
check whether a candidate corner contains a tree.

- **Part 1** treats each tree as the top-left corner. For each side length
  that fits in the map, move that far right, down, and both right and down.
  If all three positions contain trees, count one square. In the example
  with trees in the four corners of a 5×5 map, the top-left tree finds
  exactly one square with side length four.
- **Part 2** treats each pair of trees as opposite corners. Rotate their
  diagonal 90° around its midpoint to find the other two corners. Both
  corners must land on grid cells with trees. In the diamond example,
  rotating the line between the left and right trees gives the top and
  bottom trees. The square is found again from that second diagonal, so
  divide the diagonal count by two.

Parsing takes O(width × height) time and O(height + T) extra space for the
row slices and T tree coordinates. After parsing, Part 1 takes
O(T × min(width, height)) time and O(1) extra space. Part 2 takes O(T²) time
and O(T) extra space for the list of trees used to enumerate pairs.

## Day 4 · Perilous Pier

For a repeat of length `p`, barcode position `i` uses instruction slot
`i % p`, counting from zero. A candidate length works if every known color
that lands in the same slot agrees. Question marks impose no constraints.
Try lengths from one upward and stop at the first one that works.

- **Part 1** starts the slot numbering over on each line and adds the
  shortest lengths. For `?rv`, one slot fails because it would need to
  print both red and violet. Two slots work because red goes in slot 1 and
  violet in slot 0, giving `vrv`. The six example barcodes total `16`.
- **Part 2** joins the lines before checking any lengths, so slots carry
  across line breaks. The joined example needs `16` instructions, and
  `rrovbrgogryybvro` is one repeat that works.

The solver scans the input once and checks only known colors for each
candidate length. With N input bytes, K known colors, and minimum length P,
Part 2 takes O(N + K × P) time and O(N) extra space. Part 1 takes
O(N + Σ(Kᵢ × Pᵢ)) time across the lines and O(R + L) extra space for R line
slices and working storage for the longest barcode of length L.

## Day 5 · Rhythmic Factory

Treat each display value as a state and each button as a move to another
state. Start at `0` and explore the moves one press at a time. When the same
number appears by two different routes, its next moves are identical. We
keep it only once and sum all the distinct values at the end.

- **Part 1** stops after three layers of button presses. In the example,
  `[9][oct]` reaches `11` in two presses, then `[bksp]` reaches `1`
  in the third. The example's 21 distinct values sum to `4268`.
- **Part 2** keeps exploring until there are no new display values. A button
  that would produce more than four digits leaves the display as it was,
  so it adds nothing to the search. There are only 10,000 possible display
  values, from `0` through `9999`. The example values sum to `35332647`.

After parsing, both parts take O(S × B × D) time and O(S + D) extra
space, where S is the number of reachable displays, B is the number of
buttons, and D bounds the digits processed by one button operation.

## Getting started

From this directory:

```bash
swift build
swift run Day01
swift run Day02
swift run Day03
swift run Day04
swift run Day05
swift test
```

Run each puzzle from this directory. It reads `input.txt` from its own
source directory and reports an error if the file cannot be read.
For each subsequent day, add a source directory, an executable target in
`Package.swift`, and a corresponding test target. Document time and space
complexity for both parts as you solve them.

The 2025 package remains at the repository root; run its commands from there.
