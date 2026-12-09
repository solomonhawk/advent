import fixture
import gleam/dict
import gleam/set
import lib/board
import lib/square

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
    square.new(5)
    |> square.insert(#(2, 2), 1)

  assert board.find_center(subject) == Ok(1)
}

pub fn filter_connection_candidates_test() {
  let assert Ok(map) = board.parse(fixture.day(6))

  let t = fn(point: square.Point) {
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
