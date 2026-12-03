import gleam/int
import gleam/list
import gleam/order.{type Order}
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub type Map {
  Map(width: Int, height: Int, trees: Set(Point))
}

pub type Point {
  Point(x: Int, y: Int)
}

pub type Square =
  List(Point)

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
  use map <- result.try(parse(input))

  map
  |> find_squares()
  |> list.length()
  |> int.to_string()
  |> Ok()
}

pub fn part2(_input: String) -> Result(String, String) {
  Ok("Unimplemented")
}

// --- end entrypoints ---

pub fn parse(input: String) -> Result(Map, String) {
  let rows = input |> string.trim() |> string.split("\n")

  let trees =
    rows
    |> list.index_map(fn(row, y) {
      list.index_map(string.split(row, ""), fn(col, x) { #(col, Point(x, y)) })
    })
    |> list.flatten()
    |> list.filter_map(fn(entry) {
      case entry {
        #("#", point) -> Ok(point)
        _ -> Error("Ground")
      }
    })
    |> set.from_list()

  case list.length(rows) {
    0 -> Error("Invalid input")
    n ->
      Ok(Map(
        width: list.length(
          list.first(rows) |> result.unwrap("") |> string.split(""),
        ),
        height: n,
        trees: trees,
      ))
  }
}

pub fn find_squares(map: Map) -> List(Square) {
  set.fold(map.trees, [], fn(found_squares, anchor) {
    int.range(
      from: anchor.x + 1,
      to: map.width,
      with: found_squares,
      run: fn(candidate_squares, x) {
        let square = build_square(anchor: anchor, size: x - anchor.x)

        case set.is_subset(square |> set.from_list(), of: map.trees) {
          True -> [square, ..candidate_squares]
          False -> candidate_squares
        }
      },
    )
  })
}

/// Assumes size is sensible (i.e. positive, non-zero)
///
pub fn build_square(anchor anchor: Point, size size: Int) -> Square {
  [
    anchor,
    Point(x: anchor.x + size, y: anchor.y),
    Point(x: anchor.x + size, y: anchor.y + size),
    Point(x: anchor.x, y: anchor.y + size),
  ]
}

pub fn squares_are_equal(s1 s1: Square, s2 s2: Square) -> Bool {
  list.sort(s1, by: compare_points) == list.sort(s2, by: compare_points)
}

pub fn compare_points(p1 p1: Point, p2 p2: Point) -> Order {
  case p1.x, p1.y {
    x, y if x == p2.x && y == p2.y -> order.Eq
    x, y if x < p2.x || y < p2.y -> order.Lt
    _, _ -> order.Gt
  }
}
