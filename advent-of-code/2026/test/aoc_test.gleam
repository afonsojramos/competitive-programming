import day01
import gleam/result
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn dusty_shed_example_test() {
  let input =
    "57\n57\n55\n57\n76\n78\n57\n45\n43\n78\n43\n76\n43\n78\n57\n45\n57\n76\n43\n43\n76\n"
  assert day01.solve(input) == Ok(#(186_276, 193_050))
}

pub fn requires_three_distinct_ids_test() {
  assert result.is_error(day01.solve("1\n2\n1"))
}

pub fn rejects_malformed_id_test() {
  assert result.is_error(day01.solve("1\n2\n3\ninvalid"))
}
