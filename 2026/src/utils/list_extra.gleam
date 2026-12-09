import gleam/io
import gleam/list
import gleam/option.{type Option}
import gleam/string
import utils/debug

pub fn remove_first(items: List(a), target: a) -> List(a) {
  case items {
    [] -> []
    [first, ..rest] if first == target -> rest
    [first, ..rest] -> [first, ..remove_first(rest, target)]
  }
}

pub fn cartesian_product(xs: List(a)) -> List(#(a, a)) {
  list.flat_map(xs, fn(x) { list.map(xs, fn(y) { #(x, y) }) })
}

pub fn rfold_cartesian_product(xs: List(a), r: Int) -> List(List(a)) {
  let unique_xs = list.unique(xs)
  do_rfold_cartesian_product(unique_xs, r)
}

fn do_rfold_cartesian_product(xs: List(a), r: Int) -> List(List(a)) {
  case r {
    n if n <= 0 -> [[]]
    _ -> {
      let rest = do_rfold_cartesian_product(xs, r - 1)
      list.flat_map(xs, fn(x) { list.map(rest, fn(tail) { [x, ..tail] }) })
    }
  }
}

pub fn pprint(xs: List(a), count: Option(Int)) -> List(a) {
  case debug.enabled() {
    True ->
      xs
      |> list.take(option.unwrap(count, list.length(xs)))
      |> list.map(string.inspect)
      |> string.join(", ")
      |> io.println()
    False -> Nil
  }

  xs
}
