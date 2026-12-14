import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/pair
import gleam/result
import gleam/set.{type Set}
import gleam/string
import lib/vec
import utils/debug

pub type Point =
  vec.Vec2D

pub type Board {
  Board(size: Int, data: Dict(Point, Int), unique_values: Set(Int))
}

pub fn new(size: Int) -> Board {
  Board(size, dict.new(), set.new())
}

/// mapping of light ID to connected light IDs
pub type LightMap =
  Dict(Int, Set(Int))

// nolint: label_possible
pub fn insert(board: Board, point: Point, id: Int) -> Result(Board, String) {
  case point {
    #(x, y) if x >= board.size || y >= board.size || x < 0 || y < 0 ->
      Error("Invalid point")
    _ -> {
      case set.contains(board.unique_values, id) {
        True -> Error("Duplicate value detected")
        False ->
          Ok(
            Board(
              ..board,
              data: dict.insert(board.data, point, id),
              unique_values: set.insert(board.unique_values, id),
            ),
          )
      }
    }
  }
}

pub fn fold(board: Board, initial: a, with fun: fn(a, #(Int, Int)) -> a) -> a {
  int.range(0, board.size, [], fn(acc, y) {
    int.range(0, board.size, acc, fn(acc, x) { list.prepend(acc, #(x, y)) })
  })
  |> list.fold(initial, fun)
}

pub fn can_insert(
  board: Board,
  point: Point,
  id: Int,
  find_connected_ids: fn(Int) -> Set(Int),
) -> Bool {
  use <- bool.guard(when: set.contains(board.unique_values, id), return: False)

  placed_neighbor_ids(point, board)
  |> list.all(fn(n) { set.contains(find_connected_ids(n), id) })
}

pub fn pprint(board: Board) -> Nil {
  use <- bool.guard(when: !debug.enabled(), return: Nil)

  int.range(0, board.size, [], fn(acc, y) {
    int.range(0, board.size, [], fn(acc, x) {
      case dict.get(board.data, #(x, y)) {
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

pub fn find_center(board: Board) -> Result(Int, String) {
  let center = board.size / 2

  dict.get(board.data, #(center, center))
  |> result.replace_error("No center point found")
}

/// Solve takes a list of ordered points, a board, and a map and returns a
/// solved board - where each point on the board has an id assigned to it.
///
/// The process is a breadth-first constraint-solving search proceeding serially
/// column by column and row by row satisfying wire (edges/connections)
/// constraints to the cells above and to the left.
///
/// At each step we:
///   1. take the next point as the focus (to be solved)
///   2. finds an anchor point (either the point to the left or above if no
///      left point)
///   2. finds all connected light IDs to that anchor, and then filters those
///      based on the coordinate of the point being solved
///   3. assign a valid connected ID to the point and recurse
///
/// nolint: label_possible, deep_nesting
pub fn solve(
  points: List(Point),
  board: Board,
  map: LightMap,
) -> Result(Board, String) {
  case points {
    [] -> Ok(board)
    [point, ..rest_points] -> {
      use anchor_id <- result.try(next_anchor(point, board))

      let connected_ids =
        connections(map, anchor_id)
        |> filter_connection_candidates(by: map, via: point, size: board.size)

      case set.size(connected_ids) {
        0 -> Error("No connected nodes")
        _ -> {
          list.find_map(set.to_list(connected_ids), fn(id) {
            case can_insert(board, point, id, fn(n) { connections(map, n) }) {
              False -> Error("Invalid placement")
              True -> {
                insert(board, point, id)
                |> result.try(solve(rest_points, _, map))
              }
            }
          })
          |> result.replace_error("No solution found")
        }
      }
    }
  }
}

/// Takes a set of Light IDs and filters down the candidates based on whether
/// each one has a suitable number of connections (wires/edges) based on the
/// coordinate where it is being placed (corners can only have 2 wires, edges
/// have 3 and all other points must have 4).
///
pub fn filter_connection_candidates(
  from ids: Set(Int),
  by map: LightMap,
  via point: Point,
  size size: Int,
) -> Set(Int) {
  let limit = case point {
    #(0, 0) -> 2
    #(0, y) if y == size - 1 -> 2
    #(x, 0) if x == size - 1 -> 2
    #(x, y) if x == size - 1 && y == size - 1 -> 2
    #(x, _) if x == 0 -> 3
    #(x, _) if x == size - 1 -> 3
    #(_, y) if y == 0 -> 3
    #(_, y) if y == size - 1 -> 3
    _ -> 4
  }

  set.filter(ids, fn(id) { set.size(connections(map, id)) == limit })
}

/// nolint: label_possible
pub fn find_id(board: Board, id: Int) -> Result(Point, String) {
  dict.to_list(board.data)
  |> list.find(fn(entry) { entry.1 == id })
  |> result.map(pair.first)
  |> result.replace_error("ID: " <> int.to_string(id) <> " not found")
}

// --- parsing ---

pub fn parse(input: String) -> Result(LightMap, String) {
  string.trim(input)
  |> string.split("\n")
  |> list.map(parse_row)
  |> result.all()
  |> result.map(fn(ws) {
    list.fold(ws, dict.new(), fn(acc, x) { dict.combine(x, acc, set.union) })
  })
}

fn parse_row(s: String) -> Result(LightMap, String) {
  case string.split_once(s, "-") {
    Ok(#(a, b)) -> {
      case parse_lhs(a), parse_rhs(b) {
        Ok(x), Ok(ys) -> Ok(build_map(from: x, to: ys))
        _, _ -> Error("Invalid input")
      }
    }
    Error(_) -> Error("Invalid input")
  }
}

fn parse_lhs(x: String) -> Result(Int, String) {
  int.parse(x) |> result.replace_error("Invalid lhs")
}

fn parse_rhs(x: String) -> Result(Set(Int), String) {
  case
    string.split(x, ",")
    |> list.map(int.parse)
    |> result.all()
  {
    Ok(xs) -> Ok(set.from_list(xs))
    Error(_) -> Error("Invalid rhs")
  }
}

// --- end parsing ---

// --- private ---

fn build_map(from x: Int, to ys: Set(Int)) -> LightMap {
  set.to_list(ys)
  |> list.map(fn(n) { #(n, set.from_list([x])) })
  |> dict.from_list()
  |> dict.insert(x, ys)
}

pub fn find_corners(map: LightMap) -> List(Int) {
  map
  |> dict.filter(fn(_k, v) { set.size(v) == 2 })
  |> dict.keys()
}

fn connections(map: LightMap, id: Int) -> Set(Int) {
  dict.get(map, id) |> result.unwrap(set.new())
}

fn next_anchor(point: Point, board: Board) -> Result(Int, String) {
  case point {
    #(x, y) if x == 0 -> dict.get(board.data, #(x, y - 1))
    #(x, y) -> dict.get(board.data, #(x - 1, y))
  }
  |> result.replace_error("Point not found")
}

fn placed_neighbor_ids(point: Point, board: Board) -> List(Int) {
  let #(px, py) = point

  [#(px, py - 1), #(px - 1, py)]
  |> list.filter_map(fn(p) { dict.get(board.data, p) })
}
