import days/day03.{Map, Point, Square}
import fixture
import gleam/list
import gleam/set

pub fn parse_builds_map_from_grid_test() {
  let assert Ok(input) = day03.parse("#.\n.#\n")

  assert input.width == 2
  assert input.height == 2
  assert input.trees
    == set.from_list([
      Point(x: 0, y: 0),
      Point(x: 1, y: 1),
    ])
}

pub fn parse_rejects_empty_input() {
  let assert Error(message) = day03.parse("")
  assert message == "Invalid input"
}

pub fn parse_returns_map_for_valid_input_test() {
  let assert Ok(input) =
    day03.parse(
      "#...#
.....
.....
.....
#...#",
    )

  assert input
    == Map(
      width: 5,
      height: 5,
      trees: set.from_list([
        Point(0, 0),
        Point(0, 4),
        Point(4, 0),
        Point(4, 4),
      ]),
    )
}

pub fn build_square_returns_corners_test() {
  assert day03.squares_are_equal(
    day03.build_square(Point(0, 0), 1),
    Square(p1: Point(0, 0), p2: Point(1, 0), p3: Point(1, 1), p4: Point(0, 1)),
  )
}

pub fn find_squares_test() {
  let input =
    Map(
      width: 5,
      height: 5,
      trees: set.from_list([
        Point(0, 0),
        Point(0, 4),
        Point(4, 0),
        Point(4, 4),
      ]),
    )

  let result = day03.find_squares(input)

  assert list.length(result) == 1
  let assert Ok(square) = list.first(result)

  assert day03.squares_are_equal(
    square,
    Square(
      p1: day03.Point(x: 0, y: 0),
      p2: day03.Point(x: 4, y: 0),
      p3: day03.Point(x: 4, y: 4),
      p4: day03.Point(x: 0, y: 4),
    ),
  )
}

pub fn find_squares_finds_only_complete_squares_test() {
  // #.###
  // .##.#
  // ##.##
  // .#.#.
  // .##.#
  let input =
    Map(
      width: 5,
      height: 5,
      trees: set.from_list([
        Point(0, 0),
        Point(0, 2),
        Point(1, 1),
        Point(1, 2),
        Point(1, 3),
        Point(1, 4),
        Point(2, 0),
        Point(2, 1),
        Point(2, 4),
        Point(3, 0),
        Point(3, 2),
        Point(3, 3),
        Point(4, 0),
        Point(4, 1),
        Point(4, 2),
        Point(4, 4),
      ]),
    )

  let result = day03.find_squares(input)

  assert list.length(result) == 1
  let assert Ok(square) = list.first(result)

  assert day03.squares_are_equal(
    square,
    Square(
      p1: day03.Point(x: 1, y: 1),
      p2: day03.Point(x: 4, y: 1),
      p3: day03.Point(x: 4, y: 4),
      p4: day03.Point(x: 1, y: 4),
    ),
  )
}

pub fn part1_correctness_test() {
  let assert Ok(answer) = day03.part1(fixture.day(3))
  assert answer == "5"
}

pub fn part2_correctness_test() {
  let assert Ok(answer) =
    day03.part2(
      "#.###
.##.#
##.##
.#.#.
.##.#",
    )

  assert answer == "5"
}
