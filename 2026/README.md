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
| [06](https://adventofcode.com/2026/day/6) | Obscured Airfield | Solved | Solved | [Swift](Sources/Day06/Day06.swift) | [Tests](Tests/Day06Tests/Day06Tests.swift) |
| [07](https://adventofcode.com/2026/day/7) | Lava Flows | Solved | Solved | [Swift](Sources/Day07/Day07.swift) | [Tests](Tests/Day07Tests/Day07Tests.swift) |
| [08](https://adventofcode.com/2026/day/8) | Word Pass | Solved | Solved | [Swift](Sources/Day08/Day08.swift) | [Tests](Tests/Day08Tests/Day08Tests.swift) |
| [09](https://adventofcode.com/2026/day/9) | Soft Serve Machine | Solved | Solved | [Swift](Sources/Day09/Day09.swift) | [Tests](Tests/Day09Tests/Day09Tests.swift) |
| [10](https://adventofcode.com/2026/day/10) | Icy Expanse | Solved | Solved | [Swift](Sources/Day10/Day10.swift) | [Tests](Tests/Day10Tests/Day10Tests.swift) |
| [11](https://adventofcode.com/2026/day/11) | Sprawling Warehouse | Solved | Solved | [Swift](Sources/Day11/Day11.swift) | [Tests](Tests/Day11Tests/Day11Tests.swift) |
| [12](https://adventofcode.com/2026/day/12) | Santa’s Workshop | Solved | Complete (no separate answer) | [Swift](Sources/Day12/Day12.swift) | [Tests](Tests/Day12Tests/Day12Tests.swift) |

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

## Day 6 · Obscured Airfield

Each wire connects neighbors in both directions. A corner has exactly two
wires. Pick a corner as the origin and use breadth-first search to count
the shortest wire paths from it and from a neighboring corner of the square.
If the corners are at `(0, 0)` and `(s, 0)`, a light at `(x, y)` is
`x + y` steps from the first and `s - x + y` steps from the second. The
difference gives `x`, then the first distance gives `y`.

- **Part 1** picks the light halfway along both axes. In the 3×3 example,
  this is the light at local coordinate `(1, 1)`, which has ID `6`.
- **Part 2** tries the eight combinations of swapping the axes and
  flipping their directions. For each, it shifts the grid to put one
  anchor in place and checks the other anchors. In the example, the
  unique matching orientation puts light `7` at `12,22`.

Reconstructing the grid takes O(V + E) time and space for V lights and E
wires. After reconstruction, Part 1 reads the saved center in O(1) time.
Part 2 takes O(A) time for A anchors because it tries eight orientations.
Both parts use O(1) extra space after reconstruction.

## Day 7 · Lava Flows

Each clue becomes an equation. A fixed location is `A = (x, y)`, an offset
is `B - A = (dx, dy)`, and a midpoint is `2M - A - B = (0, 0)`. The solver
uses the same coefficients for both axes. It combines equations to cancel
other names, saving the target name for last. Keeping the equations in
integer form avoids rounding even when an intermediate location is fractional.

- **Part 1** solves for `SHOVEL`. In the puzzle example, the clues give
  `D = (10501,13717)` and then `C = (10410,13777)`. Averaging `C` and
  `F = (9960,13817)` puts the shovel at `10185,13797`.
- **Part 2** solves for `X`, which can appear on the right-hand side of a
  clue. In a small test example, if `M` is halfway between `X` and `A`,
  `M = (10,20)`, and `A = X + (4,-2)`, then `M = X + (2,-1)`. Working
  backward gives `X = (8,21)`.

For M clues and N distinct names, each part takes O(M × N²) time and
O(M + N²) space in the worst case. The solver stores only nonzero
coefficients, so a clue that mentions few names starts with a small row.

## Day 8 · Word Pass

Step `n` appends `n` letters, so after that step the string has grown by
`n × (n + 1) / 2` letters. Binary search finds the first step whose string
is long enough to contain a requested position. That step copied its source
backward, so the first letter of the appended block came from the last
letter of the source range. Follow that relationship back until the
position lands in the seed. For example, step 2 copies `bc` as `cb`, so
position 7 in the example comes from position 3.

- **Part 1** traces each requested letter starting at the given position.
  The example starts at `60` and gives `dceacbed`.
- **Part 2** adds `100000000000000` to the starting position and traces
  the letters the same way. The shifted example gives `edebcaac` without
  building the expanded string.

After parsing, both parts take O(L log(P + 1)) time and O(L) extra space
for L password letters ending at position P. Each backward jump reduces
the index to roughly its square root, so the binary searches get cheaper
at each jump. The stored seed uses O(S) space for S letters.

## Day 9 · Soft Serve Machine

Give each damaged cell all six trace shapes as candidates. Neighboring
cells must agree about the connection on their shared edge. Edges of the
board and obstructions cannot connect. Whenever a cell loses a candidate,
check its neighbors again because they may now be able to rule out more shapes.

- **Part 1** stops when these local checks cannot narrow the choices
  any further. In the first example, the top-left cell can only turn down
  and right, making it an `F`. The cell just left of the first obstruction
  becomes a `7`. Together they force a horizontal trace between them.
  Add the print time only for cells with one known shape, multiplying each
  base time by `1 + row + 1000 × column` with zero-based positions.
  The first example totals `290521` microseconds.
- **Part 2** also tracks which cells are joined by forced connections. If
  an optional edge would close a loop before it includes every trace, rule
  it out and repeat the local checks. If choices remain, try the fewest
  available shapes at one cell and backtrack if a choice fails. The fully
  repaired first example totals `662985` microseconds.

Part 1 takes O(N) time and space for N cells because each cell can lose
only a fixed number of candidates. For B cells still ambiguous after
the local checks, Part 2 takes O(6^B × N² log N) worst-case time and
O((B + 1) × N) space. Each pass over forced paths visits the board once
with union and lookup operations, and each successful pass removes at
least one candidate. Backtracking can keep a board per choice on its stack.

## Day 10 · Icy Expanse

The solver checks that each robot lives in a separate connected area with
one shelter. Robots in separate areas cannot collide, so the solver can
precompute where each direction sends a robot from every reachable tile.
A direction blocked by a crystal leaves that robot in place. Shelter tiles
still behave like paths when a robot receives another move.

- **Part 1** uses breadth-first search to find each robot's shortest route
  and adds the route lengths in that region. In the first example, the
  three routes take `8 + 8 + 12 = 28` moves. Multiplying the three example
  region totals gives `48384`.
- **Part 2** searches states containing every robot's position. Each
  broadcast applies one direction to the entire state. To guide the
  search, the solver works backward from the shelters for each pair of
  robots to find their minimum remaining broadcasts. The largest of
  these pair distances is a lower bound for the whole region because
  any solution for the group must also work for each pair. The example
  minimums are `21`, `16`, and `34`, giving `11424`.

Part 1 takes O(C) time and space including preprocessing, for C map cells.
For a Part 2 region with K robots, P position pairs across all the pair
tables, and R joint states, the search takes O(C + P + R × (K² + log R))
time and O(C + P + R × K) space. R can grow with the product of the robots'
area sizes.

## Day 11 · Sprawling Warehouse

- **Part 1** starts with `acc = 2026` and runs the program in order. Each
  condition checks the value before the instruction. In the example, the
  first instruction is skipped because `2026` is greater than `460`, then
  `1538 - 2026` gives `-488`. The final example value is `3545`.
- **Part 2** starts at the end with the range `2026...2026`. For each
  instruction, work out which inputs could produce any current output.
  Undo an addition by subtracting its constant. Undo `X - acc` by
  subtracting each endpoint from `X` and reversing their order. For a
  conditional instruction, keep these inputs only where the condition
  is true. Also keep unchanged output values where the condition is false,
  because those inputs would skip the instruction. Equality belongs to
  the skipped branch for both `<` and `>`.

For example, the final instruction adds `-359`, so it must have received
`2385` to produce `2026`. The instruction before it is
`4769 - acc if acc < 2385`. It can reach `2385` either by reflecting
`2384` or by leaving `2385` alone. These two inputs merge into one range,
`2384...2385`. Repeating this process leaves 40 locations in the example.

After parsing N instructions, Part 1 takes O(N) time and O(1) extra space.
Part 2 takes O(N × R log(R + 1)) time and O(R) extra space, where R is the
largest number of disjoint ranges at any step. It counts every integer in
each final range without enumerating the locations.

## Day 12 · Santa’s Workshop

Start with each mundane room and find the shortest distances between its
doorways. A room can then be represented by its doorways and these distances.
A doorway that cannot reach any other exterior doorway is a dead end and
can be dropped.

- **Part 1** combines the room summaries from the bottom up. For each
  template, join neighboring rooms where their doorways line up, charging
  one step to cross. Find the shortest paths between the combined room's
  exterior doorways and save that summary for the next level. Reusing the
  summary for every copy of a room avoids building the full map. At the top,
  take the shortest path from any left doorway to any right doorway of
  room `T`. The example takes `40` steps with no recursive expansions and
  `19472200` steps with eight.
- **Part 2** is the finale and is complete without a separate answer.

For each room at each level, with B exterior doorways, V graph nodes, and E
edges, the shortest-path searches take O(B × (V + E) log(V + 1)) time and
use O(V + E + B²) space for the graph, search, and resulting summary. The
algorithm also keeps the room summaries for the levels it is combining.

## Getting started

From this directory:

```bash
swift build
swift run Day01
swift run Day02
swift run Day03
swift run Day04
swift run Day05
swift run Day06
swift run Day07
swift run Day08
swift run Day09
swift run Day10
swift run Day11
swift run Day12
swift test
```

Run each puzzle from this directory. It reads `input.txt` from its own
source directory and reports an error if the file cannot be read.
For each subsequent day, add a source directory, an executable target in
`Package.swift`, and a corresponding test target. Document time and space
complexity for both parts as you solve them.

The 2025 package remains at the repository root; run its commands from there.
