import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

pub type Map {
  Map(width: Int, height: Int, trees: Set(Point))
}

pub type Point {
  Point(x: Int, y: Int)
}

pub type Square {
  /// p1 is the anchor
  Square(p1: Point, p2: Point, p3: Point, p4: Point)
}

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
  use map <- result.try(parse(input))

  map
  |> find_squares()
  |> list.length()
  |> int.to_string()
  |> Ok()
}

pub fn part2(input: String) -> Result(String, String) {
  use map <- result.try(parse(input))

  map
  |> count_rotated_squares()
  |> int.to_string()
  |> Ok()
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
      from: 1,
      to: min_dimension(anchor, map),
      with: found_squares,
      run: fn(candidate_squares, size) {
        let square = build_square(anchor: anchor, size: size)

        case set.is_subset(square |> square_to_set(), of: map.trees) {
          True -> [square, ..candidate_squares]
          False -> candidate_squares
        }
      },
    )
  })
}

fn count_rotated_squares(map: Map) -> Int {
  list.fold(all_points(map), 0, fn(count, anchor) {
    int.range(
      from: 1,
      to: min_dimension(anchor, map),
      with: count,
      run: fn(count, size) {
        count + count_rotations(anchor: anchor, size: size, map: map)
      },
    )
  })
}

fn count_rotations(anchor anchor: Point, size size: Int, map map: Map) -> Int {
  int.range(from: 0, to: size, with: 0, run: fn(acc, offset) {
    case
      set.contains(map.trees, Point(anchor.x + offset, anchor.y))
      && set.contains(map.trees, Point(anchor.x + size, anchor.y + offset))
      && set.contains(
        map.trees,
        Point(anchor.x + size - offset, anchor.y + size),
      )
      && set.contains(map.trees, Point(anchor.x, anchor.y + size - offset))
    {
      True -> acc + 1
      False -> acc
    }
  })
}

fn min_dimension(anchor: Point, map: Map) -> Int {
  int.min(map.width - anchor.x, map.height - anchor.y)
}

/// Assumes size is sensible (i.e. positive, non-zero)
///
pub fn build_square(anchor anchor: Point, size size: Int) -> Square {
  Square(
    p1: anchor,
    p2: Point(x: anchor.x + size, y: anchor.y),
    p3: Point(x: anchor.x + size, y: anchor.y + size),
    p4: Point(x: anchor.x, y: anchor.y + size),
  )
}

pub fn squares_are_equal(s1 s1: Square, s2 s2: Square) -> Bool {
  s1.p1 == s2.p1 && s1.p2 == s2.p2
}

fn all_points(map: Map) -> List(Point) {
  int.range(from: 0, to: map.width, with: [], run: fn(acc_x, x) {
    int.range(from: 0, to: map.height, with: acc_x, run: fn(acc_y, y) {
      [Point(x, y), ..acc_y]
    })
  })
}

fn square_to_set(s: Square) -> Set(Point) {
  set.from_list([s.p1, s.p2, s.p3, s.p4])
}
