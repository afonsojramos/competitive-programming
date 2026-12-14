import day06
import gleam/result

pub fn airfield_example_test() {
  let manual = "7-8\n6-9,8\n1-4,6\n5-7,6,2\n9-2,4\n3-1\n8-3"
  let anchors = [#(1, 11, 20), #(2, 10, 22), #(3, 12, 20)]
  assert day06.locate(manual, anchors, 7) == Ok(#(6, "12,22"))
}

pub fn repeated_wires_test() {
  let manual =
    "1-2,4\r\n2-3,5\r\n3-6\r\n4-5,7\r\n5-2,6,8\r\n6-9\r\n7-8\r\n8-9\r\n"
  let anchors = [#(1, 0, 0), #(3, 2, 0), #(7, 0, 2)]
  assert day06.locate(manual, anchors, 8) == Ok(#(5, "1,2"))
}

pub fn inner_ring_test() {
  // A 5-by-5 grid numbered by row, with wires listed from alternating lights.
  let manual =
    "2-1,3,7
4-3,5,9
6-1,7,11
8-3,7,9,13
10-5,9,15
12-7,11,13,17
14-9,13,15,19
16-11,17,21
18-13,17,19,23
20-15,19,25
22-17,21,23
24-19,23,25"
  let anchors = [#(1, 10, 10), #(5, 10, 6), #(21, 6, 10)]
  assert day06.locate(manual, anchors, 8) == Ok(#(13, "9,8"))
  assert result.is_error(day06.locate(manual, anchors, 26))
}

pub fn invalid_manual_test() {
  assert result.is_error(day06.solve(""))
  assert result.is_error(day06.solve("1-2,x"))
  assert result.is_error(day06.solve("1-1"))
  assert result.is_error(day06.solve("1-2,3\n4-2,3"))
}
