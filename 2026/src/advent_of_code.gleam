import argv
import gleam/io
import gleam/list
import p1/p1
import p2/p2

pub fn main() {
  case argv.load().arguments |> list.first {
    Ok("1") -> p1.p1()
    Ok("2") -> p2.p2()
    Error(Nil) -> io.println_error("Please enter a problem number")
    _ -> io.println_error("Not a valid problem number")
  }
}
