import day05
import gleam/result

pub fn microwave_example_test() {
  assert day05.solve("[9] [*9] [/2] [1->9] [oct] [bksp]")
    == Ok(#(4268, 35_332_647))
}

pub fn distinct_displays_test() {
  assert day05.solve("[1] [1]") == Ok(#(123, 1234))
  assert day05.solve("[bksp] [oct] [*11]") == Ok(#(0, 0))
  assert day05.solve("[0->8]\r\n[8->1]") == Ok(#(9, 9))
  assert day05.solve("[12] [bksp]") == Ok(#(122_670, 2692))
}

pub fn four_digit_limit_test() {
  let assert Ok(#(_, largest)) = day05.solve("[9999] [*2]")
  assert largest == 9999
  // Backspace cannot recover a smaller value from a rejected press.
  let assert Ok(#(_, overflow)) = day05.solve("[10000] [bksp]")
  assert overflow == 0
}

pub fn invalid_buttons_test() {
  assert result.is_error(day05.solve(""))
  assert result.is_error(day05.solve("[/0]"))
  assert result.is_error(day05.solve("[-1]"))
  assert result.is_error(day05.solve("[1->]"))
  assert result.is_error(day05.solve("[9] [oct"))
}
