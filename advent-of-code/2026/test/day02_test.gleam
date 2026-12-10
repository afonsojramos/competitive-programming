import day02
import gleam/result

pub fn watering_robot_test() {
  assert day02.solve("obbvb\r\n") == Ok(#(16, 25))
  assert day02.solve("roygbv") == Ok(#(11, 31))
  assert day02.solve("vbgyor") == Ok(#(30, 31))
  assert day02.solve("vvvvvv") == Ok(#(35, 35))
}

pub fn longest_program_examples_test() {
  assert day02.solve("vrvbvg") == Ok(#(21, 33))
  assert day02.solve("groovyyoyo") == Ok(#(37, 55))
  assert day02.solve("roygbvroygbvroygbv") == Ok(#(23, 103))
}

pub fn full_laps_test() {
  assert day02.solve("rrr") == Ok(#(18, 18))
  assert day02.solve("") == Ok(#(0, 0))
}

pub fn unknown_waypoint_test() {
  assert result.is_error(day02.solve("rxv"))
}
