import gleam/io
import gleam/list
import gleam/option.{type Option}
import gleam/string

pub fn debug_list(l: List(a), count: Option(Int)) -> List(a) {
  l
  |> list.take(option.unwrap(count, list.length(l)))
  |> list.map(string.inspect)
  |> string.join(", ")
  |> io.println()
  l
}
