import gleam/list
import gleam/pair
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Point =
  #(Int, Int)

pub fn solve(input: String) -> Result(#(Int, Int), String) {
  let rows =
    input
    |> string.replace("\r\n", "\n")
    |> string.remove_suffix("\n")
    |> string.split("\n")

  case rows {
    [] | ["", ..] -> Error("Expected a non-empty forest map.")
    [first, ..] -> {
      use trees <- result.try(read_forest(rows, string.code_unit_size(first)))
      Ok(count_squares(trees))
    }
  }
}

fn read_forest(rows: List(String), width: Int) -> Result(Set(Point), String) {
  use trees, row <- list.try_fold(list.index_map(rows, pair.new), set.new())
  let #(line, y) = row
  case string.code_unit_size(line) == width {
    True -> read_row(line, 0, y, trees)
    False -> Error("Expected all forest rows to have the same width.")
  }
}

fn read_row(
  line: String,
  x: Int,
  y: Int,
  trees: Set(Point),
) -> Result(Set(Point), String) {
  case line {
    "" -> Ok(trees)
    "." <> rest -> read_row(rest, x + 1, y, trees)
    "#" <> rest -> read_row(rest, x + 1, y, set.insert(trees, #(x, y)))
    _ -> Error("Expected a tree (#) or open ground (.).")
  }
}

fn count_squares(trees: Set(Point)) -> #(Int, Int) {
  use counts, top <- set.fold(trees, #(0, 0))
  use counts, right <- set.fold(trees, counts)
  let #(x, y) = top
  let #(rx, ry) = right
  let dx = rx - x
  let dy = ry - y

  // Every square has exactly one clockwise edge pointing right and either
  // level or down. Rotate that edge a quarter turn to find the other corners.
  case
    dx > 0
    && dy >= 0
    && set.contains(trees, #(x - dy, y + dx))
    && set.contains(trees, #(rx - dy, ry + dx))
  {
    False -> counts
    True -> {
      let #(aligned, total) = counts
      case dy {
        0 -> #(aligned + 1, total + 1)
        _ -> #(aligned, total + 1)
      }
    }
  }
}
