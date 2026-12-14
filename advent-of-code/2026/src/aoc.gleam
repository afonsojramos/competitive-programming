import argv
import day01
import day02
import day03
import day04
import day05
import day06
import gleam/function
import gleam/int
import gleam/io
import simplifile

pub fn main() -> Nil {
  case argv.load().arguments {
    [path] | ["1", path] -> run(path, day01.solve, int.to_string)
    ["2", path] -> run(path, day02.solve, int.to_string)
    ["3", path] -> run(path, day03.solve, int.to_string)
    ["4", path] -> run(path, day04.solve, int.to_string)
    ["5", path] -> run(path, day05.solve, int.to_string)
    ["6", path] -> run(path, day06.solve, function.identity)
    _ -> panic as "Usage: gleam run -- <1|2|3|4|5|6> <input-file>"
  }
}

fn run(
  path: String,
  solve: fn(String) -> Result(#(Int, a), String),
  format: fn(a) -> String,
) -> Nil {
  let input = case simplifile.read(path) {
    Ok(input) -> input
    Error(reason) ->
      panic as { path <> ": " <> simplifile.describe_error(reason) }
  }
  case solve(input) {
    Ok(#(part1, part2)) -> {
      io.println("Part 1: " <> int.to_string(part1))
      io.println("Part 2: " <> format(part2))
    }
    Error(message) -> panic as message
  }
}
