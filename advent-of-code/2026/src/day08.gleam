import gleam/int
import gleam/result
import gleam/string

const shift = 100_000_000_000_000

pub fn solve(input: String) -> Result(#(String, String), String) {
  let lines =
    input
    |> string.replace("\r\n", "\n")
    |> string.remove_suffix("\n")
    |> string.split("\n")

  case lines {
    [
      "Seed: " <> seed,
      "Password start: " <> start,
      "Password length: " <> length,
    ] -> {
      use start <- result.try(positive(start))
      use length <- result.try(positive(length))
      let size = string.length(seed)
      case size < 2 {
        True -> Error("Expected at least two seed letters to reach step 2.")
        False -> {
          let read = password(seed, size, _, length)
          Ok(#(read(start), read(start + shift)))
        }
      }
    }
    _ -> Error("Expected a seed, password start and password length.")
  }
}

fn positive(text: String) -> Result(Int, String) {
  case int.parse(text) {
    Ok(n) if n > 0 -> Ok(n)
    _ -> Error("Expected a positive password start and length.")
  }
}

fn password(seed: String, size: Int, start: Int, length: Int) -> String {
  let last = start + length - 1
  let letters = {
    use letters, position <- int.range(last, start - 1, [])
    let index = original(position, size) - 1
    [string.slice(seed, index, 1), ..letters]
  }
  string.concat(letters)
}

// Step n ends at seed size + 1 + 2 + ... + n. Its last letter was
// copied from position n, and each step left moves right in the source.
fn original(position: Int, size: Int) -> Int {
  case position <= size {
    True -> position
    False -> {
      let offset = position - size
      let n = step(offset, 1, offset)
      original(n + triangular(n) - offset, size)
    }
  }
}

// Find the first step whose appended letters reach this offset.
fn step(offset: Int, low: Int, high: Int) -> Int {
  let mid = { low + high } / 2
  case low == high, triangular(mid) < offset {
    True, _ -> low
    False, True -> step(offset, mid + 1, high)
    False, False -> step(offset, low, mid)
  }
}

fn triangular(n: Int) -> Int {
  n * { n + 1 } / 2
}
