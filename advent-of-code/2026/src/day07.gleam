import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string

// Both coordinates obey the same equation, so eliminate them together.
type Equation {
  Equation(terms: Dict(String, Int), x: Int, y: Int)
}

pub fn solve(input: String) -> Result(#(String, String), String) {
  use equations <- result.try(
    input
    |> string.replace("\r\n", "\n")
    |> string.remove_suffix("\n")
    |> string.split("\n")
    |> list.try_map(parse),
  )
  use shovel <- result.try(locate(equations, "SHOVEL"))
  use barrel <- result.try(locate(equations, "X"))
  Ok(#(shovel, barrel))
}

fn parse(line: String) -> Result(Equation, String) {
  case string.split(line, " ") {
    [name, "is", "at", xy] -> coordinates(dict.from_list([#(name, 1)]), xy)
    [name, "is", delta, "from", origin] ->
      coordinates(difference(name, origin), delta)
    [name, "is", "between", a, "and", b] -> {
      // Twice the midpoint equals the sum of its endpoints.
      let terms = add(difference(name, a), difference(name, b))
      Ok(Equation(terms, 0, 0))
    }
    _ -> Error("Expected a location instruction.")
  }
}

fn coordinates(
  terms: Dict(String, Int),
  text: String,
) -> Result(Equation, String) {
  let parsed = {
    use #(x, y) <- result.try(string.split_once(text, ","))
    use x <- result.try(int.parse(x))
    use y <- result.try(int.parse(y))
    Ok(Equation(terms, x, y))
  }
  result.replace_error(parsed, "Expected two integer coordinates.")
}

fn difference(a: String, b: String) -> Dict(String, Int) {
  case a == b {
    True -> dict.new()
    False -> dict.from_list([#(a, 1), #(b, -1)])
  }
}

fn add(a: Dict(String, Int), b: Dict(String, Int)) -> Dict(String, Int) {
  dict.combine(a, b, fn(x, y) { x + y })
  |> dict.filter(fn(_, coefficient) { coefficient != 0 })
}

fn locate(equations: List(Equation), target: String) -> Result(String, String) {
  use pivots <- result.try({
    use pivots, equation <- list.try_fold(equations, dict.new())
    insert(pivots, equation, target)
  })
  case dict.get(pivots, target) {
    Error(_) -> Error("Could not locate " <> target)
    Ok(Equation(terms, x, y)) -> {
      let assert Ok(scale) = dict.get(terms, target)
      case x % scale, y % scale {
        0, 0 -> Ok(int.to_string(x / scale) <> "," <> int.to_string(y / scale))
        _, _ -> Error("Expected integer coordinates for " <> target)
      }
    }
  }
}

type Pivots =
  Dict(String, Equation)

fn insert(
  pivots: Pivots,
  row: Equation,
  target: String,
) -> Result(Pivots, String) {
  // Always eliminate the target last. Its pivot then contains no other
  // locations, even when the rest of the map is underdetermined.
  let names = dict.keys(row.terms) |> list.sort(string.compare)
  case names {
    [] if row.x == 0 && row.y == 0 -> Ok(pivots)
    [] -> Error("Conflicting location instructions.")
    [first, second, ..] if first == target -> pivot(pivots, row, target, second)
    [first, ..] -> pivot(pivots, row, target, first)
  }
}

fn pivot(
  pivots: Pivots,
  row: Equation,
  target: String,
  name: String,
) -> Result(Pivots, String) {
  case dict.get(pivots, name) {
    Error(_) -> Ok(dict.insert(pivots, name, row))
    Ok(known) -> {
      // Cross-multiply to keep the elimination exact without fractions.
      let assert Ok(a) = dict.get(known.terms, name)
      let assert Ok(b) = dict.get(row.terms, name)
      // Cancel common factors before they compound across rows.
      let common = gcd(int.absolute_value(a), int.absolute_value(b))
      let a = a / common
      let b = b / common
      let left = dict.map_values(row.terms, fn(_, c) { a * c })
      let right = dict.map_values(known.terms, fn(_, c) { -b * c })
      let reduced =
        Equation(
          add(left, right),
          a * row.x - b * known.x,
          a * row.y - b * known.y,
        )
      insert(pivots, reduced, target)
    }
  }
}

fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}
