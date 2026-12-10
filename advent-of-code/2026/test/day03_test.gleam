import day03
import gleam/result

pub fn tilted_square_test() {
  let map = ".#...\n....#\n.....\n#....\n...#."
  assert day03.solve(map) == Ok(#(0, 1))
}

pub fn overlapping_squares_test() {
  let map = "#.###\n.##.#\n##.##\n.#.#.\n.##.#"
  assert day03.solve(map) == Ok(#(1, 5))
  assert day03.solve("###\n###\n###") == Ok(#(5, 6))
}

pub fn rectangular_map_test() {
  assert day03.solve("...##\r\n...##\r\n") == Ok(#(1, 1))
  assert day03.solve("....") == Ok(#(0, 0))
}

pub fn malformed_map_test() {
  assert result.is_error(day03.solve(""))
  assert result.is_error(day03.solve("##\n#"))
  assert result.is_error(day03.solve("?#\n##"))
}
