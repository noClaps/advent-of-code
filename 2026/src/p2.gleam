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

  // part 2: cheated using https://github.com/voytxt/aoc-gleam/blob/main/src/aoc_2026/day02_2.gleam
  let ans =
    file
    // start at 'r'
    |> list.prepend("r")
    // distance from 'r' to next char
    |> list.map(fn(char) {
      case char {
        "o" -> 1
        "y" -> 2
        "g" -> 3
        "b" -> 4
        "v" -> 5
        // this is so that the 'r' -> 'r' move happens first, which will always be the biggest since we start at 'r'
        "r" -> 6
        _ -> panic
      }
    })
    // sort by largest distance from 'r' (greedy algorithm)
    |> list.sort(fn(a, b) { int.compare(b, a) })
    // calculate total distance
    |> list.window_by_2
    |> list.map(fn(a) { distance(a.0, a.1) })
    |> int.sum

  echo ans
  Nil
}

fn distance(from, to) {
  case from, to {
    _, _ if from == to -> 6
    _, _ if from < to -> to - from
    _, _ if from > to -> { to + 6 } - from
    _, _ -> panic
  }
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
