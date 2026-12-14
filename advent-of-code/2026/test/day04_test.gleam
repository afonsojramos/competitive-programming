import day04
import gleam/result

pub fn separate_barcodes_example_test() {
  let input = "rgbrgbrgbr\n?rv\no??v???y\n??bg?v??\n??b?????\n???"
  let assert Ok(#(cost, _)) = day04.solve(input)
  assert cost == 16
}

pub fn joined_barcode_example_test() {
  let input =
    "rro??\n?g\n?g???\n??r?????\n??g?\n??\nyy?v?o\n???v\nb?g??\n?y??v?or\n????r?o\n??\n?????\n?r??v?r"
  let assert Ok(#(_, cost)) = day04.solve(input)
  assert cost == 16
}

pub fn repetitions_test() {
  assert day04.solve("r?r?g") == Ok(#(3, 3))
  assert day04.solve("rgbrg") == Ok(#(3, 3))
  assert day04.solve("rg\r\nb\r\nrgb\r\n") == Ok(#(6, 3))
  assert day04.solve("?\n???") == Ok(#(2, 1))
}

pub fn invalid_barcode_test() {
  assert result.is_error(day04.solve(""))
  assert result.is_error(day04.solve("r\n\nb"))
  assert result.is_error(day04.solve("rX?"))
}
