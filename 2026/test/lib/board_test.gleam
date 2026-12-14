import fixture
import gleam/dict
import gleam/set
import lib/board

pub fn board_insert_bounds_error_test() {
  let subject = board.new(5)

  assert board.insert(subject, #(0, 6), 0) == Error("Invalid point")
  assert board.insert(subject, #(6, 0), 0) == Error("Invalid point")
  assert board.insert(subject, #(-1, 0), 0) == Error("Invalid point")
  assert board.insert(subject, #(0, -1), 0) == Error("Invalid point")
}

pub fn board_insert_duplicate_error_test() {
  let assert Ok(subject) =
    board.new(5)
    |> board.insert(#(0, 0), 0)

  assert board.insert(subject, #(0, 1), 0) == Error("Duplicate value detected")
}

pub fn board_insert_success_test() {
  let assert Ok(subject) =
    board.new(5)
    |> board.insert(#(0, 0), 0)

  assert board.insert(subject, #(0, 1), 1)
    == Ok(board.Board(
      size: 5,
      data: dict.from_list([#(#(0, 0), 0), #(#(0, 1), 1)]),
      unique_values: set.from_list([0, 1]),
    ))
}

pub fn can_insert_test() {
  let assert Ok(subject) =
    board.new(5)
    |> board.insert(#(0, 0), 0)

  assert board.can_insert(subject, #(0, 0), 1, fn(_) { set.new() }) == True
}

pub fn parse_test() {
  assert board.parse(fixture.day(6))
    == Ok(
      dict.from_list([
        #(1, set.from_list([3, 4, 6])),
        #(2, set.from_list([5, 9])),
        #(3, set.from_list([1, 8])),
        #(4, set.from_list([1, 9])),
        #(5, set.from_list([2, 6, 7])),
        #(6, set.from_list([1, 5, 8, 9])),
        #(7, set.from_list([5, 8])),
        #(8, set.from_list([3, 6, 7])),
        #(9, set.from_list([2, 4, 6])),
      ]),
    )
}

pub fn find_center_test() {
  let assert Ok(subject) =
    board.new(5)
    |> board.insert(#(2, 2), 1)

  assert board.find_center(subject) == Ok(1)
}

pub fn filter_connection_candidates_test() {
  let assert Ok(map) = board.parse(fixture.day(6))

  let t = fn(point: board.Point) {
    board.filter_connection_candidates(
      from: set.from_list([1, 2, 3, 4, 5, 6, 7, 8, 9]),
      by: map,
      via: point,
      size: 3,
    )
  }

  // corners
  assert t(#(0, 0)) == set.from_list([4, 2, 3, 7])
  assert t(#(0, 2)) == set.from_list([4, 2, 3, 7])
  assert t(#(2, 2)) == set.from_list([4, 2, 3, 7])
  assert t(#(2, 0)) == set.from_list([4, 2, 3, 7])

  // edges
  assert t(#(0, 1)) == set.from_list([9, 1, 8, 5])
  assert t(#(2, 1)) == set.from_list([9, 1, 8, 5])
  assert t(#(1, 2)) == set.from_list([9, 1, 8, 5])
  assert t(#(1, 0)) == set.from_list([9, 1, 8, 5])

  // center
  assert t(#(1, 1)) == set.from_list([6])
}
