import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub fn main() {
  let file =
    simplifile.read("src/input.txt")
    |> result.unwrap("")
    |> string.trim
    |> string.split("")
  let ans =
    list.fold(file, #(0, "r"), fn(acc, char) { waypoints(acc.1, char, acc.0) })
  echo ans.0

  // originally cheated using
  // https://github.com/voytxt/aoc-gleam/blob/main/src/aoc_2026/day02_2.gleam
  // but i figured it out on my own eventually
  let ans =
    file
    |> list.map(fn(a) {
      case a {
        "r" -> #(a, 6)
        "v" -> #(a, 5)
        "b" -> #(a, 4)
        "g" -> #(a, 3)
        "y" -> #(a, 2)
        "o" -> #(a, 1)
        _ -> panic
      }
    })
    |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
    |> list.fold(#(0, "r"), fn(acc, char) { waypoints(acc.1, char.0, acc.0) })
  echo ans.0

  Nil
}

fn waypoints(current, search, n) {
  let next = case current {
    "r" -> "o"
    "o" -> "y"
    "y" -> "g"
    "g" -> "b"
    "b" -> "v"
    _ -> "r"
  }
  case next {
    next if next == search -> #(n + 1, next)
    _ -> waypoints(next, search, n + 1)
  }
}
