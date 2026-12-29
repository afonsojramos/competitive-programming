import argv
import day01
import day02
import day03
import day04
import day05
import day06
import day07
import day08
import gleam/function
import gleam/int
import gleam/io
import simplifile

pub fn main() -> Nil {
  let number = int.to_string
  let text = function.identity
  case argv.load().arguments {
    [path] | ["1", path] -> run(path, day01.solve, number, number)
    ["2", path] -> run(path, day02.solve, number, number)
    ["3", path] -> run(path, day03.solve, number, number)
    ["4", path] -> run(path, day04.solve, number, number)
    ["5", path] -> run(path, day05.solve, number, number)
    ["6", path] -> run(path, day06.solve, number, text)
    ["7", path] -> run(path, day07.solve, text, text)
    ["8", path] -> run(path, day08.solve, text, text)
    _ -> panic as "Usage: gleam run -- <1|2|3|4|5|6|7|8> <input-file>"
  }
}

fn run(
  path: String,
  solve: fn(String) -> Result(#(a, b), String),
  format_first: fn(a) -> String,
  format_second: fn(b) -> String,
) -> Nil {
  let input = case simplifile.read(path) {
    Ok(input) -> input
    Error(reason) ->
      panic as { path <> ": " <> simplifile.describe_error(reason) }
  }
  case solve(input) {
    Ok(#(part1, part2)) -> {
      io.println("Part 1: " <> format_first(part1))
      io.println("Part 2: " <> format_second(part2))
    }
    Error(message) -> panic as message
  }
}
