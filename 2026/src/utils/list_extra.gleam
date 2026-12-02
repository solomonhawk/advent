import gleam/list

pub fn cartesian_product(xs: List(a)) -> List(#(a, a)) {
  list.flat_map(xs, fn(x) { list.map(xs, fn(y) { #(x, y) }) })
}
