import gleam/int
import gleam/list
import gleam/result
import gleam/string

const cycle = 6

pub fn solve(input: String) -> Result(#(Int, Int), String) {
  use stops <- result.try(
    input |> string.trim |> string.to_graphemes |> list.try_map(waypoint),
  )
  Ok(#(list.fold(stops, 0, advance), longest_distance(stops)))
}

// Each color is the distance to its first occurrence after the starting red.
fn waypoint(color: String) -> Result(Int, String) {
  case color {
    "o" -> Ok(1)
    "y" -> Ok(2)
    "g" -> Ok(3)
    "b" -> Ok(4)
    "v" -> Ok(5)
    "r" -> Ok(cycle)
    _ -> Error("Expected a waypoint from roygbv.")
  }
}

fn advance(position: Int, stop: Int) -> Int {
  let lap_start = position - position % cycle
  let next = lap_start + stop
  case next > position {
    True -> next
    False -> next + cycle
  }
}

fn longest_distance(stops: List(Int)) -> Int {
  // A full lap per instruction is the upper bound. By the time the robot
  // reaches the smallest stop, it has lost at least (cycle - smallest) steps.
  // Visiting stops in descending order loses exactly that many in total.
  let smallest = list.fold(stops, cycle, int.min)
  list.length(stops) * cycle - { cycle - smallest }
}
