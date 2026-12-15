import day07
import gleam/result

pub fn lava_flows_example_test() {
  let input =
    "A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B"
  assert day07.solve(input <> "\nX is at 0,0") == Ok(#("10185,13797", "0,0"))
}

pub fn shared_origin_test() {
  let input =
    "SHOVEL is between A and B\r\nA is +2,-4 from C\r\nB is -2,+0 from C\r\nC is -0,+1 from D\r\nD is at -3,0\r\n"
  assert day07.solve(input <> "X is between C and C") == Ok(#("-3,-1", "-3,1"))
}

pub fn simultaneous_clues_test() {
  let input =
    "A is +4,-6 from X
SHOVEL is between A and X
SHOVEL is at 10,10
G is +0,-0 from H"
  assert day07.solve(input) == Ok(#("10,10", "8,13"))
}

pub fn reverse_midpoint_test() {
  let input =
    "SHOVEL is at 1,2
A is between SHOVEL and X
A is at -2,5
X is +0,+0 from X"
  assert day07.solve(input) == Ok(#("1,2", "-5,8"))
}

pub fn unresolved_clues_test() {
  let input = "SHOVEL is at 0,0\n"
  assert result.is_error(day07.solve(input <> "X is +0,+0 from Y"))
  assert result.is_error(day07.solve(input <> "X is at 1,x"))
  assert result.is_error(day07.solve(input <> "X is at 1,2\nX is at 3,4"))
  assert result.is_error(day07.solve(
    input <> "X is between SHOVEL and B\nB is at 1,0",
  ))
}
