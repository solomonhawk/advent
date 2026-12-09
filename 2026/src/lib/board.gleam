import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import lib/square.{type Point, type Square}

/// mapping of light ID to connected light IDs
pub type LightMap =
  Dict(Int, Set(Int))

pub fn find_center(board: Square) -> Result(Int, String) {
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
/// nolint: label_possible, deep_nesting -- self explanatory
pub fn solve(
  points: List(Point),
  board: Square,
  map: LightMap,
) -> Result(Square, String) {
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
            case
              square.can_insert(board, point, id, fn(n) { connections(map, n) })
            {
              False -> Error("Invalid placement")
              True -> {
                square.insert(board, point, id)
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

pub fn build_map(x: Int, ys: Set(Int)) -> LightMap {
  set.to_list(ys)
  |> list.map(fn(n) { #(n, set.from_list([x])) })
  |> dict.from_list()
  |> dict.insert(x, ys)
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
        Ok(x), Ok(ys) -> Ok(build_map(x, ys))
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

pub fn find_corners(map: LightMap) -> List(Int) {
  map
  |> dict.filter(fn(_k, v) { set.size(v) == 2 })
  |> dict.keys()
}

fn connections(map: LightMap, id: Int) -> Set(Int) {
  dict.get(map, id) |> result.unwrap(set.new())
}

fn next_anchor(point: Point, board: Square) -> Result(Int, String) {
  case point {
    #(x, y) if x == 0 -> dict.get(board.data, #(x, y - 1))
    #(x, y) -> dict.get(board.data, #(x - 1, y))
  }
  |> result.replace_error("Point not found")
}
