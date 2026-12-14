import argv
import day01
import day02
import day03
import day04
import day05
import gleam/int
import gleam/io
import simplifile

pub fn main() -> Nil {
  let #(solve, path) = case argv.load().arguments {
    [path] | ["1", path] -> #(day01.solve, path)
    ["2", path] -> #(day02.solve, path)
    ["3", path] -> #(day03.solve, path)
    ["4", path] -> #(day04.solve, path)
    ["5", path] -> #(day05.solve, path)
    _ -> panic as "Usage: gleam run -- <1|2|3|4|5> <input-file>"
  }
  let input = case simplifile.read(path) {
    Ok(input) -> input
    Error(reason) ->
      panic as { path <> ": " <> simplifile.describe_error(reason) }
  }
  case solve(input) {
    Ok(#(part1, part2)) -> {
      io.println("Part 1: " <> int.to_string(part1))
      io.println("Part 2: " <> int.to_string(part2))
    }
    Error(message) -> panic as message
  }
}
