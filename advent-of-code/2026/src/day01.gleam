import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/string

pub fn solve(input: String) -> Result(#(Int, Int), String) {
  use counts <- result.try(
    input
    |> string.trim
    |> string.split("\n")
    |> list.try_fold(dict.new(), count_id),
  )
  let ranked =
    counts
    |> dict.to_list
    |> list.sort(by: fn(a, b) { int.compare(b.1, a.1) })
    |> list.map(pair.first)

  case ranked {
    [_, _, _, ..] ->
      Ok(#(product_of_three(ranked), product_of_three(list.reverse(ranked))))
    _ -> Error("Expected at least three distinct IDs.")
  }
}

fn count_id(
  counts: Dict(Int, Int),
  line: String,
) -> Result(Dict(Int, Int), String) {
  use id <- result.try(
    line
    |> string.trim
    |> int.parse
    |> result.replace_error("Expected one integer ID per line."),
  )
  let count = dict.get(counts, id) |> result.unwrap(0)
  Ok(dict.insert(counts, id, count + 1))
}

fn product_of_three(ids: List(Int)) -> Int {
  ids |> list.take(3) |> int.product
}
