import Foundation

let inputPath = CommandLine.arguments.dropFirst().first
    ?? URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("../inputs/day12.txt").path
guard let text = try? String(contentsOfFile: inputPath, encoding: .utf8) else {
    FileHandle.standardError.write(Data("Could not read \(inputPath) as UTF-8.\n".utf8))
    exit(1)
}
let input = text.replacingOccurrences(of: "\r\n", with: "\n").trimmingCharacters(in: .whitespacesAndNewlines)

typealias Orientation = [(row: Int, column: Int)]

struct Shape {
    let cells: Orientation
    let width: Int
    let height: Int
}

func parseShape(_ lines: [String]) -> Shape {
    var cells: [(Int, Int)] = []
    for (r, line) in lines.enumerated() {
        for (c, ch) in line.enumerated() {
            if ch == "#" {
                cells.append((r, c))
            }
        }
    }
    let height = lines.count
    let width = lines.map { $0.count }.max() ?? 0
    return Shape(cells: cells, width: width, height: height)
}

// Generate all rotations and flips of a shape
func allOrientations(of shape: Shape) -> [Orientation] {
    var orientations: Set<String> = []
    var result: [Orientation] = []

    var cells = shape.cells

    for _ in 0..<4 {  // 4 rotations
        for flip in 0..<2 {  // original and flipped
            var current = cells
            if flip == 1 {
                // Flip horizontally
                current = current.map { (-$0.0, $0.1) }
            }

            // Normalize: shift to have minimum at (0, 0)
            let minR = current.map { $0.0 }.min()!
            let minC = current.map { $0.1 }.min()!
            current = current.map { ($0.0 - minR, $0.1 - minC) }
            current.sort { $0.0 == $1.0 ? $0.1 < $1.1 : $0.0 < $1.0 }

            let key = current.map { "\($0.0),\($0.1)" }.joined(separator: ";")
            if !orientations.contains(key) {
                orientations.insert(key)
                result.append(current)
            }
        }
        // Rotate 90 degrees clockwise: (r, c) -> (c, -r)
        cells = cells.map { ($0.1, -$0.0) }
    }

    return result
}

struct Region {
    let width: Int
    let height: Int
    let counts: [Int]
}

// Each placement lists the board cells covered by one orientation of a present.
func placements(of orientations: [Orientation], in region: Region) -> [[Int]] {
    var placements: [[Int]] = []
    for cells in orientations {
        let height = cells.map { $0.row }.max()! + 1
        let width = cells.map { $0.column }.max()! + 1
        guard height <= region.height, width <= region.width else { continue }
        for y in 0...(region.height - height) {
            for x in 0...(region.width - width) {
                placements.append(cells.map { (y + $0.row) * region.width + x + $0.column })
            }
        }
    }
    return placements
}

func fits(_ region: Region, shapes: [Shape], orientations: [[Orientation]]) -> Bool {
    let required = shapes.indices.filter { region.counts[$0] > 0 }
    guard !required.isEmpty else { return true }

    let area = region.width * region.height
    let filled = required.reduce(0) { $0 + region.counts[$1] * shapes[$1].cells.count }
    guard filled <= area else { return false }

    // One present per disjoint square always fits, regardless of orientation.
    let slot = required.map { max(shapes[$0].width, shapes[$0].height) }.max()!
    let slots = (region.width / slot) * (region.height / slot)
    if region.counts.reduce(0, +) <= slots { return true }

    let candidates = shapes.indices.map { index in
        region.counts[index] > 0 ? placements(of: orientations[index], in: region) : []
    }
    let presents = required.sorted { candidates[$0].count < candidates[$1].count }
        .flatMap { repeatElement($0, count: region.counts[$0]) }
    var occupied = Array(repeating: false, count: area)

    func place(_ index: Int, startingAt first: Int) -> Bool {
        guard index < presents.count else { return true }
        let shape = presents[index]
        for position in first..<candidates[shape].count {
            let cells = candidates[shape][position]
            guard cells.allSatisfy({ !occupied[$0] }) else { continue }
            for cell in cells { occupied[cell] = true }
            // Identical presents are interchangeable. Try their placements in order.
            let sameShapeNext = index + 1 < presents.count && presents[index + 1] == shape
            if place(index + 1, startingAt: sameShapeNext ? position + 1 : 0) { return true }
            for cell in cells { occupied[cell] = false }
        }
        return false
    }

    return place(0, startingAt: 0)
}

func invalidInput() -> Never {
    FileHandle.standardError.write(Data("Expected numbered present shapes followed by region dimensions and counts.\n".utf8))
    exit(1)
}

let sections = input.components(separatedBy: "\n\n")
var shapes: [Shape] = []
for section in sections.dropLast() {
    let lines = section.components(separatedBy: "\n")
    let rows = Array(lines.dropFirst())
    guard lines.first == "\(shapes.count):", let first = rows.first, !first.isEmpty,
          rows.allSatisfy({ $0.count == first.count && $0.allSatisfy { $0 == "#" || $0 == "." } }) else { invalidInput() }
    let shape = parseShape(rows)
    guard !shape.cells.isEmpty else { invalidInput() }
    shapes.append(shape)
}
guard let regionSection = sections.last, !shapes.isEmpty else { invalidInput() }
let orientations = shapes.map(allOrientations)

var part1 = 0
for line in regionSection.split(separator: "\n") {
    let parts = line.split(separator: ":")
    guard parts.count == 2 else { invalidInput() }
    let dimensions = parts[0].split(separator: "x", omittingEmptySubsequences: false)
    let fields = parts[1].split(whereSeparator: { $0.isWhitespace })
    let counts = fields.compactMap { Int($0) }
    guard dimensions.count == 2, let width = Int(dimensions[0]), let height = Int(dimensions[1]),
          width > 0, height > 0, fields.count == shapes.count, counts.count == shapes.count,
          counts.allSatisfy({ $0 >= 0 }) else { invalidInput() }
    if fits(Region(width: width, height: height, counts: counts), shapes: shapes, orientations: orientations) {
        part1 += 1
    }
}
print("Part 1: \(part1)")
