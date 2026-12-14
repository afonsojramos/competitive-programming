import gleam/dict.{type Dict}
import gleam/list
import gleam/result
import gleam/string

pub fn solve(input: String) -> Result(#(Int, Int), String) {
  use barcodes <- result.try(
    input
    |> string.replace("\r\n", "\n")
    |> string.remove_suffix("\n")
    |> string.split("\n")
    |> list.try_map(parse_barcode),
  )

  let separate =
    list.fold(barcodes, 0, fn(total, barcode) {
      total + shortest_period(barcode, 1)
    })
  let joined = shortest_period(list.flatten(barcodes), 1)
  Ok(#(separate, joined))
}

fn parse_barcode(line: String) -> Result(List(String), String) {
  case line {
    "" -> Error("Expected a non-empty barcode on each line.")
    _ -> {
      let bands = string.to_graphemes(line)
      case list.all(bands, string.contains("roygbv?", _)) {
        True -> Ok(bands)
        False ->
          Error("Expected a color from roygbv or an unreadable band (?).")
      }
    }
  }
}

fn shortest_period(bands: List(String), period: Int) -> Int {
  case fits(bands, period, 0, dict.new()) {
    True -> period
    False -> shortest_period(bands, period + 1)
  }
}

// Positions with the same remainder share a printer instruction. An unreadable
// band leaves that instruction free for a later color to determine.
fn fits(
  bands: List(String),
  period: Int,
  position: Int,
  instructions: Dict(Int, String),
) -> Bool {
  case bands {
    [] -> True
    ["?", ..rest] -> fits(rest, period, position + 1, instructions)
    [color, ..rest] -> {
      let slot = position % period
      case dict.get(instructions, slot) {
        Ok(previous) if previous != color -> False
        Ok(_) -> fits(rest, period, position + 1, instructions)
        Error(_) ->
          fits(
            rest,
            period,
            position + 1,
            dict.insert(instructions, slot, color),
          )
      }
    }
  }
}
