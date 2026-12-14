import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Button =
  fn(Int) -> Int

type Limit {
  Presses(Int)
  FourDigits
}

pub fn solve(input: String) -> Result(#(Int, Int), String) {
  use buttons <- result.try(
    input
    |> string.trim
    |> string.replace("\n", " ")
    |> string.replace("\r", " ")
    |> string.replace("\t", " ")
    |> string.split(" ")
    |> list.filter(fn(token) { token != "" })
    |> list.try_map(parse_button),
  )

  case buttons {
    [] -> Error("Expected at least one microwave button.")
    _ -> Ok(#(total(buttons, Presses(3)), total(buttons, FourDigits)))
  }
}

fn total(buttons: List(Button), limit: Limit) -> Int {
  let start = set.from_list([0])
  explore(buttons, limit, start, start)
  |> set.to_list
  |> int.sum
}

// Each round discovers displays in the fewest possible presses. Returning to
// the same display later cannot unlock any new button sequences.
fn explore(
  buttons: List(Button),
  limit: Limit,
  seen: Set(Int),
  frontier: Set(Int),
) -> Set(Int) {
  case limit, set.is_empty(frontier) {
    Presses(0), _ | _, True -> seen
    _, False -> {
      let next = {
        use found, value <- set.fold(frontier, set.new())
        use found, press <- list.fold(buttons, found)
        let display = press(value)
        case
          { limit == FourDigits && display > 9999 }
          || set.contains(seen, display)
        {
          True -> found
          False -> set.insert(found, display)
        }
      }
      let remaining = case limit {
        Presses(n) -> Presses(n - 1)
        FourDigits -> FourDigits
      }
      explore(buttons, remaining, set.union(seen, next), next)
    }
  }
}

fn parse_button(token: String) -> Result(Button, String) {
  case string.split_once(token, "]") {
    Ok(#("[" <> label, "")) -> parse_label(label)
    _ -> Error("Expected a button in square brackets.")
  }
}

fn parse_label(label: String) -> Result(Button, String) {
  case string.split(label, "->") {
    ["oct"] -> Ok(fn(n) { decimal(int.to_base8(n)) })
    ["bksp"] -> Ok(fn(n) { n / 10 })
    ["*" <> digits] -> {
      use factor <- result.try(number(digits))
      Ok(fn(n) { n * factor })
    }
    ["/" <> digits] -> {
      use divisor <- result.try(number(digits))
      case divisor {
        0 -> Error("Cannot divide by zero.")
        _ -> Ok(fn(n) { n / divisor })
      }
    }
    [digits] -> {
      use _ <- result.try(number(digits))
      Ok(fn(n) { decimal(int.to_string(n) <> digits) })
    }
    [from, to] -> {
      use _ <- result.try(number(from))
      use _ <- result.try(number(to))
      Ok(fn(n) { int.to_string(n) |> string.replace(from, to) |> decimal })
    }
    _ -> Error("Expected one replacement per button.")
  }
}

fn number(digits: String) -> Result(Int, String) {
  case digits {
    "+" <> _ | "-" <> _ -> Error("Expected unsigned digits.")
    _ -> int.parse(digits) |> result.replace_error("Expected unsigned digits.")
  }
}

fn decimal(digits: String) -> Int {
  let assert Ok(value) = int.parse(digits)
  value
}
