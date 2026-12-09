import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import lib/board
import lib/square

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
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
    square.new(size)
    |> square.insert(#(0, 0), anchor_id),
  )

  // drop #(0, 0) because we already populated it
  let points = square.fold(tboard, [], list.prepend) |> list.drop(1)

  use solved_board <- result.try(board.solve(points, tboard, map))

  square.pprint(solved_board)
  find_center(solved_board) |> result.map(int.to_string)
  board.find_center(solved_board) |> result.map(int.to_string)
}

pub fn part2(_input: String) -> Result(String, String) {
  Error("Not implemented")
}
// --- end entrypoints ---
