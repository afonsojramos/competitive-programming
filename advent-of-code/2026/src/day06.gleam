import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Grid =
  Dict(Int, Set(Int))

type Distances =
  Dict(Int, Int)

pub fn solve(input: String) -> Result(#(Int, String), String) {
  locate(input, [#(1, 47, 30), #(2, 29, 59), #(3, 56, 35)], 2026)
}

pub fn locate(
  input: String,
  anchors: List(#(Int, Int, Int)),
  target: Int,
) -> Result(#(Int, String), String) {
  use grid <- result.try(
    input
    |> string.replace("\r\n", "\n")
    |> string.remove_suffix("\n")
    |> string.split("\n")
    |> list.try_fold(dict.new(), wire_lights),
  )
  let corners =
    grid
    |> dict.filter(fn(_, neighbors) { set.size(neighbors) == 2 })
    |> dict.keys

  case corners {
    [_, _, _, _] -> {
      let distances =
        list.map(corners, fn(corner) {
          measure(grid, [corner], dict.from_list([#(corner, 0)]), 1)
        })
      use middle <- result.try(center(grid, distances))
      use sum <- result.try(
        diagonal(distances, anchors, target, fn(x, y) { x + y }),
      )
      use difference <- result.try(
        diagonal(distances, anchors, target, fn(x, y) { x - y }),
      )
      let x = { sum + difference } / 2
      let y = { sum - difference } / 2
      Ok(#(middle, int.to_string(x) <> "," <> int.to_string(y)))
    }
    _ -> Error("Expected four corners.")
  }
}

fn wire_lights(grid: Grid, line: String) -> Result(Grid, String) {
  case string.split_once(line, "-") {
    Error(_) ->
      Error("Expected a light ID followed by a dash and its neighbors.")
    Ok(#(source, targets)) -> {
      use light <- result.try(light_id(source))
      use grid, target <- list.try_fold(string.split(targets, ","), grid)
      use neighbor <- result.try(light_id(target))
      case light == neighbor {
        True -> Error("A light cannot be wired to itself.")
        False ->
          Ok(grid |> connect(light, neighbor) |> connect(neighbor, light))
      }
    }
  }
}

fn light_id(text: String) -> Result(Int, String) {
  case int.parse(text) {
    Ok(id) if id >= 0 -> Ok(id)
    _ -> Error("Expected a non-negative light ID.")
  }
}

fn connect(grid: Grid, light: Int, neighbor: Int) -> Grid {
  use neighbors <- dict.upsert(grid, light)
  neighbors |> option.unwrap(set.new()) |> set.insert(neighbor)
}

// A breadth-first search measures one layer of lights per step.
fn measure(
  grid: Grid,
  frontier: List(Int),
  distances: Distances,
  step: Int,
) -> Distances {
  case frontier {
    [] -> distances
    _ -> {
      let #(next, measured) = {
        use acc, light <- list.fold(frontier, #([], distances))
        let assert Ok(neighbors) = dict.get(grid, light)
        use acc, neighbor <- set.fold(neighbors, acc)
        let #(next, measured) = acc
        case dict.has_key(measured, neighbor) {
          True -> acc
          False -> #([neighbor, ..next], dict.insert(measured, neighbor, step))
        }
      }
      measure(grid, next, measured, step + 1)
    }
  }
}

fn center(grid: Grid, distances: List(Distances)) -> Result(Int, String) {
  // The center is the only light equally far from all four corners.
  let candidates = {
    use light <- list.filter(dict.keys(grid))
    case list.map(distances, dict.get(_, light)) |> list.unique {
      [Ok(_)] -> True
      _ -> False
    }
  }
  case candidates {
    [light] -> Ok(light)
    _ -> Error("Expected a grid with a single center light.")
  }
}

// From one corner, distance is x + y plus a constant. From an adjacent
// corner it is x - y plus a constant. The anchors identify each corner by
// agreeing on that constant, even when the grid has been flipped.
fn diagonal(
  distances: List(Distances),
  anchors: List(#(Int, Int, Int)),
  target: Int,
  project: fn(Int, Int) -> Int,
) -> Result(Int, String) {
  let matches = {
    use from_corner <- list.filter_map(distances)
    use distance <- result.try(dict.get(from_corner, target))
    use offsets <- result.try({
      use anchor <- list.try_map(anchors)
      let #(light, x, y) = anchor
      use steps <- result.try(dict.get(from_corner, light))
      Ok(project(x, y) - steps)
    })
    case list.unique(offsets) {
      [offset] -> Ok(distance + offset)
      _ -> Error(Nil)
    }
  }
  case list.unique(matches) {
    [value] -> Ok(value)
    _ -> Error("Could not locate the target using the given lights.")
  }
}
