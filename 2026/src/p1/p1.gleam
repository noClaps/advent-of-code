import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/string
import simplifile

pub fn p1() {
  let lines =
    result.unwrap(simplifile.read("src/p1/input.txt"), "")
    |> string.split("\n")
  let ans =
    list.unique(lines)
    |> list.filter(fn(e) { !string.is_empty(e) })
    |> list.map(fn(el) { #(el, list.count(lines, fn(e) { e == el })) })
    |> list.sort(fn(a, b) {
      // case a, b {
      //   a, b if a.1 > b.1 -> order.Lt
      //   a, b if a.1 < b.1 -> order.Gt
      //   _, _ -> order.Eq
      // }
      case a, b {
        a, b if a.1 > b.1 -> order.Gt
        a, b if a.1 < b.1 -> order.Lt
        _, _ -> order.Eq
      }
    })
    |> list.take(3)
    |> list.fold(1, fn(acc, e) {
      let i = result.unwrap(int.parse(e.0), 0)
      acc * i
    })
  echo ans
  Nil
}
