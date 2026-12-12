import Foundation

struct RuntimeError: Error {
  let message: String
  init(_ message: String) {
    self.message = message
  }
}

// Usage: ./run.sh [input-file]  (defaults to input.txt)
let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "input.txt"
let lines = try! String(contentsOfFile: path, encoding: .utf8)
  .split(separator: "\n")

enum Element: Character {
  case unknown = "."
  case obstruction = "#"
  case vertical = "|"
  case horizontal = "-"
  case topLeftCorner = "F"
  case topRightCorner = "7"
  case bottomLeftCorner = "L"
  case bottomRightCorner = "J"
}

// All elements which are actually pipes
let pipeElements: [Element] = [.vertical, .horizontal, .topLeftCorner, .topRightCorner, .bottomLeftCorner, .bottomRightCorner]

func printCost(_ element: Element) -> Int {
  switch element {
  case .vertical: return 2
  case .horizontal: return 3
  case .topLeftCorner: return 5
  case .topRightCorner: return 7
  case .bottomLeftCorner: return 11
  case .bottomRightCorner: return 13
  default: return 0
  }
}

func getElementFromGrid(_ grid: [[Element]], x: Int, y: Int) -> Element {
  guard y >= 0, y < grid.count,
    x >= 0, x < grid[y].count
  else {
    return Element.obstruction
  }

  return grid[y][x]
}

func updateGrid(_ grid: inout [[Element]]) -> Int {
  var updateCount = 0

  // For every unkown
  for y in grid.indices {
    for x in grid[y].indices where grid[y][x] == .unknown {
      // If there is just one candidate, place it
      let candidates = pipeElements.filter { fits(grid, $0, x: x, y: y) }

      if candidates.count == 1 {
        grid[y][x] = candidates[0]
        updateCount += 1
      }
    }
  }

  return updateCount
}

func printCost(_ grid: inout [[Element]]) -> Int {
  var sum = 0
  for y in grid.indices {
    for x in grid[y].indices {
      let baseCost = printCost(grid[y][x])
      if baseCost == 0 {
        continue
      }

      let positionFactor = 1 + y + 1000 * x
      if sum + baseCost * positionFactor < sum {
        print("overflow")
      }
      sum += baseCost * positionFactor
    }
  }
  return sum
}

func printGrid(_ grid: inout [[Element]]) {
  for y in grid.indices {
    print(String(grid[y].map { $0.rawValue }))
  }
}

let gridSize = lines.count
var baseGrid = Array(repeating: Array(repeating: Element.unknown, count: gridSize), count: gridSize)

for (y, line) in lines.enumerated() {
  for (x, char) in line.enumerated() {
    guard let element = Element(rawValue: char) else {
      throw RuntimeError("Invalid character '\(char)' at row \(y)")
    }
    baseGrid[y][x] = element
  }
}

func solution1() -> Int {
  var grid = baseGrid
  while updateGrid(&grid) != 0 {  }
  return printCost(&grid)
}

enum Direction: CaseIterable {
  case up, right, down, left

  var dx: Int { self == .right ? 1 : self == .left ? -1 : 0 }
  var dy: Int { self == .down ? 1 : self == .up ? -1 : 0 }

  var opposite: Direction {
    switch self {
    case .up: .down
    case .right: .left
    case .down: .up
    case .left: .right
    }
  }
}


func opens(_ element: Element, _ direction: Direction) -> Bool {
  switch direction {
  case .up: [.vertical, .bottomLeftCorner, .bottomRightCorner].contains(element)
  case .right: [.horizontal, .topLeftCorner, .bottomLeftCorner].contains(element)
  case .down: [.vertical, .topLeftCorner, .topRightCorner].contains(element)
  case .left: [.horizontal, .topRightCorner, .bottomRightCorner].contains(element)
  }
}

func fits(_ grid: [[Element]], _ element: Element, x: Int, y: Int) -> Bool {
  Direction.allCases.allSatisfy { direction in
    let neighbor = getElementFromGrid(grid, x: x + direction.dx, y: y + direction.dy)
    return neighbor == .unknown || opens(element, direction) == opens(neighbor, direction.opposite)
  }
}

// Follow the loop until we reach the start again, or nil if not complete
func loopLength(_ grid: [[Element]], x startX: Int, y startY: Int) -> Int? {
  var (x, y) = (startX, startY)
  var direction = Direction.allCases.first { opens(grid[y][x], $0) }!
  var length = 0

  repeat {
    x += direction.dx
    y += direction.dy
    length += 1

    // Path goes to unkown, no loop length known
    if grid[y][x] == .unknown {
      return nil
    }

    // Pick next direction we did't come from
    let cameFrom = direction.opposite
    direction = Direction.allCases.first { opens(grid[y][x], $0) && $0 != cameFrom }!
  } while (x, y) != (startX, startY)

  return length
}

func solution2() -> Int {
  // Basic solve of grid
  var grid = baseGrid
  while updateGrid(&grid) != 0 {}
  
  // The loop is complete if equal to all non-obstructed cells
  let targetLoopLength = grid.joined().filter { $0 != .obstruction }.count
  
  var unknowns: [(x: Int, y: Int)] = []
  for y in grid.indices {
    for x in grid[y].indices where grid[y][x] == .unknown {
      unknowns.append((x, y))
    }
  }

  if unknowns.isEmpty { return printCost(&grid) }  // updateGrid solved it all

  // heuristics: given the placement at (x,y) do all neighbours still fit?
  func neighborsSolvable(x: Int, y: Int) -> Bool {
    Direction.allCases.allSatisfy { direction in
      let (nx, ny) = (x + direction.dx, y + direction.dy)
      return getElementFromGrid(grid, x: nx, y: ny) != .unknown
        || pipeElements.contains { fits(grid, $0, x: nx, y: ny) }
    }
  }

  // try each fitting pipe in each unknown cell, in order
  // Backtracking through dfs
  func solve(_ index: Int) -> Bool {
    let (x, y) = unknowns[index]

    for pipe in pipeElements where fits(grid, pipe, x: x, y: y) {
      grid[y][x] = pipe
      guard neighborsSolvable(x: x, y: y) else { continue }

      switch loopLength(grid, x: x, y: y) {
      // Full loop found!
      case targetLoopLength:
        return true

      // Loop open, solve next
      case nil where solve(index + 1): 
        return true
      
      // Not the right solution, skip
      default: break 
      }
    }

    grid[y][x] = .unknown
    return false
  }

  guard solve(0) else { return -1; }
  return printCost(&grid)
}

print("Solution 1:", solution1())
print("Solution 2:", solution2())
