import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/set.{type Set}
import gleam/string
import utils/debug

pub type Point =
  #(Int, Int)

pub type Square {
  Square(size: Int, data: Dict(Point, Int), unique_values: Set(Int))
}

pub fn new(size: Int) -> Square {
  Square(size, dict.new(), set.new())
}

// nolint: label_possible, stringly_typed_error
pub fn insert(square: Square, point: Point, id: Int) -> Result(Square, String) {
  case point {
    #(x, y) if x >= square.size || y >= square.size || x < 0 || y < 0 ->
      Error("Invalid point")
    _ -> {
      case set.contains(square.unique_values, id) {
        True -> Error("Duplicate value detected")
        False ->
          Ok(
            Square(
              ..square,
              data: dict.insert(square.data, point, id),
              unique_values: set.insert(square.unique_values, id),
            ),
          )
      }
    }
  }
}

pub fn fold(
  square: Square,
  initial: a,
  with fun: fn(a, #(Int, Int)) -> a,
) -> a {
  int.range(0, square.size, [], fn(acc, y) {
    int.range(0, square.size, acc, fn(acc, x) { list.prepend(acc, #(x, y)) })
  })
  |> list.fold(initial, fun)
}

pub fn can_insert(
  square: Square,
  point: Point,
  id: Int,
  find_connected_ids: fn(Int) -> Set(Int),
) -> Bool {
  use <- bool.guard(when: set.contains(square.unique_values, id), return: False)

  placed_neighbor_ids(point, square)
  |> list.all(fn(n) { set.contains(find_connected_ids(n), id) })
}

pub fn pprint(square: Square) -> Nil {
  use <- bool.guard(when: !debug.enabled(), return: Nil)

  int.range(0, square.size, [], fn(acc, y) {
    int.range(0, square.size, [], fn(acc, x) {
      case dict.get(square.data, #(x, y)) {
        Ok(id) -> list.append(acc, ["(" <> int.to_string(id) <> ")"])
        _ -> list.append(acc, ["( )"])
      }
    })
    |> string.join("-")
    // nolint: echo -- debug print helper
    |> echo

    acc
  })
  Nil
}

fn placed_neighbor_ids(point: Point, square: Square) -> List(Int) {
  let #(px, py) = point

  [#(px, py - 1), #(px - 1, py)]
  |> list.filter_map(fn(p) { dict.get(square.data, p) })
}
