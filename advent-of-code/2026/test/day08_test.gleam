import day08
import gleam/result

pub fn word_pass_example_test() {
  assert day08.solve("Seed: abcde\nPassword start: 60\nPassword length: 8\n")
    == Ok(#("dceacbed", "edebcaac"))
}

pub fn seed_and_first_four_steps_test() {
  assert day08.solve(
      "Seed: abcde\r\nPassword start: 1\r\nPassword length: 15\r\n",
    )
    == Ok(#("abcdeacbedccaed", "cdebcaedeaccdbc"))
}

pub fn one_letter_cannot_reach_part_two_test() {
  assert result.is_error(day08.solve(
    "Seed: a\nPassword start: 1\nPassword length: 2",
  ))
}

pub fn invalid_input_test() {
  assert result.is_error(day08.solve(
    "Seed: \nPassword start: 1\nPassword length: 2",
  ))
  assert result.is_error(day08.solve(
    "Seed: ab\nPassword start: 0\nPassword length: 2",
  ))
  assert result.is_error(day08.solve(
    "Seed: ab\nPassword start: 1\nPassword length: -1",
  ))
  assert result.is_error(day08.solve("Seed: ab"))
}

pub fn distant_start_test() {
  assert day08.solve(
      "Seed: abcde\nPassword start: 1000000000000000000\nPassword length: 8",
    )
    == Ok(#("eacbedea", "eaccdcea"))
}
