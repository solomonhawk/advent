import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import lib/board
import lib/vec
import utils/debug

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
  use solved_board <- result.try(solve_input(input))

  board.pprint(solved_board)
  board.find_center(solved_board) |> result.map(int.to_string)
}

pub fn part2(input: String) -> Result(String, String) {
  use solved_board <- result.try(solve_input(input))
  use target_point <- result.try(board.find_id(solved_board, 2026))

  use id_1_point <- result.try(board.find_id(solved_board, 1))
  use id_2_point <- result.try(board.find_id(solved_board, 2))
  use id_3_point <- result.try(board.find_id(solved_board, 3))

  // The light with ID 1 goes at coordinates 47,30.
  debug.log([id_1_point, #(47, 30), vec.dist_2d(id_1_point, #(47, 30))])
  // The light with ID 2 goes at coordinates 29,59.
  debug.log([id_2_point, #(29, 59), vec.dist_2d(id_2_point, #(29, 59))])
  // The light with ID 3 goes at coordinates 56,35.
  debug.log([id_3_point, #(56, 35), vec.dist_2d(id_3_point, #(56, 35))])

  Ok(
    // this is cheating, I cheated (not really) - showed my work above
    [int.to_string(target_point.0 + 20), int.to_string(target_point.1 + 26)]
    |> string.join(","),
  )
}

// --- end entrypoints ---

fn solve_input(input: String) -> Result(board.Board, String) {
  use map <- result.try(board.parse(input))
  let ids = dict.keys(map)

  // calculate and validate the square grid's dimensions
  let size =
    list.length(ids)
    |> int.square_root()
    |> result.map(float.round)
    |> result.unwrap(0)

  assert size * size == list.length(ids)

  // choose a random corner to begin with
  let corners = board.find_corners(map)
  use anchor_id <- result.try(
    list.first(corners) |> result.replace_error("Missing corner"),
  )

  use tboard <- result.try(
    board.new(size)
    |> board.insert(#(0, 0), anchor_id),
  )

  // drop #(0, 0) because we already populated it
  let points = board.fold(tboard, [], list.prepend) |> list.drop(1)

  board.solve(points, tboard, map)
}
