import days/day02.{Blue, Green, Orange, Red, Violet, Yellow}
import gleam/int
import gleam/list
import gleam/order
import gleam/pair
import utils/list_extra

pub fn parse_converts_letters_to_waypoints_test() {
  assert day02.parse("roygbv")
    == Ok([
      Red,
      Orange,
      Yellow,
      Green,
      Blue,
      Violet,
    ])
}

pub fn parse_trims_input_whitespace_test() {
  assert day02.parse("  roy\n\n") == Ok([Red, Orange, Yellow])
}

pub fn parse_returns_error_for_invalid_input_test() {
  assert day02.parse("rxg") == Error("Invalid waypoint: x")
}

pub fn parse_returns_error_for_empty_input() {
  assert day02.parse("") == Error("Invalid waypoint: ")
}

pub fn parse_waypoint_maps_each_letter_test() {
  assert day02.parse_waypoint("r") == Ok(Red)
  assert day02.parse_waypoint("o") == Ok(Orange)
  assert day02.parse_waypoint("y") == Ok(Yellow)
  assert day02.parse_waypoint("g") == Ok(Green)
  assert day02.parse_waypoint("b") == Ok(Blue)
  assert day02.parse_waypoint("v") == Ok(Violet)
}

pub fn parse_waypoint_rejects_uppercase_test() {
  assert day02.parse_waypoint("R") == Error("Invalid waypoint: R")
  assert day02.parse_waypoint("O") == Error("Invalid waypoint: O")
  assert day02.parse_waypoint("Y") == Error("Invalid waypoint: Y")
  assert day02.parse_waypoint("G") == Error("Invalid waypoint: G")
  assert day02.parse_waypoint("B") == Error("Invalid waypoint: B")
  assert day02.parse_waypoint("V") == Error("Invalid waypoint: V")
}

pub fn parse_waypoint_rejects_multiletter_input_test() {
  assert day02.parse_waypoint("ro") == Error("Invalid waypoint: ro")
}

pub fn position_returns_index_in_sequence_test() {
  assert day02.position(Red) == 0
  assert day02.position(Orange) == 1
  assert day02.position(Yellow) == 2
  assert day02.position(Green) == 3
  assert day02.position(Blue) == 4
  assert day02.position(Violet) == 5
}

pub fn dist_forward_without_wrap_test() {
  assert day02.dist(Red, Blue) == 4
}

pub fn dist_adjacent_forward_test() {
  assert day02.dist(Red, Orange) == 1
}

pub fn dist_wraps_around_test() {
  assert day02.dist(Violet, Red) == 1
  assert day02.dist(Blue, Orange) == 3
}

pub fn dist_same_waypoint_is_full_lap_test() {
  assert day02.dist(Red, Red) == 6
  assert day02.dist(Violet, Violet) == 6
}

pub fn dist_is_between_1_and_6_for_all_pairs_test() {
  let pairs =
    list_extra.cartesian_product([Red, Orange, Yellow, Green, Blue, Violet])

  let distances =
    list.map(pairs, fn(x) { day02.dist(pair.first(x), pair.second(x)) })

  let min = list.max(distances, order.reverse(int.compare))
  let max = list.max(distances, int.compare)

  assert min == Ok(1)
  assert max == Ok(6)
}

pub fn dist_round_trip_is_full_lap_test() {
  assert day02.dist(Red, Blue) + day02.dist(Blue, Red) == 6
}

pub fn step_with_no_remaining_waypoints_returns_state_unchanged_test() {
  let state = day02.State(current: Red, remaining_waypoints: [], distance: 20)

  assert day02.step(state) == state
}

pub fn step_accumulates_distance_across_waypoints_test() {
  let state =
    day02.State(
      current: Red,
      remaining_waypoints: [Orange, Yellow],
      distance: 0,
    )

  assert day02.step(state)
    == day02.State(current: Yellow, remaining_waypoints: [], distance: 2)
}

pub fn step_consumes_all_remaining_waypoints_test() {
  let state =
    day02.State(
      current: Red,
      remaining_waypoints: [Orange, Yellow],
      distance: 0,
    )

  let result = day02.step(state)

  assert result.remaining_waypoints == []
}

pub fn step_counts_full_lap_for_repeated_waypoint_test() {
  let state = day02.State(current: Red, remaining_waypoints: [Red], distance: 0)

  assert day02.step(state)
    == day02.State(current: Red, remaining_waypoints: [], distance: 6)
}

pub fn step_preserves_initial_distance_test() {
  let state =
    day02.State(
      current: Red,
      remaining_waypoints: [Orange, Yellow],
      distance: 20,
    )

  let result = day02.step(state)

  assert result.distance == 22
}

pub fn part1_returns_total_distance_for_fixture_test() {
  assert day02.part1("roygbv") == Ok("11")
  assert day02.part1("vbgyor") == Ok("30")
  assert day02.part1("vvvvvv") == Ok("35")
}

pub fn part1_returns_error_for_invalid_input_test() {
  assert day02.part1("3") == Error("Invalid waypoint: 3")
}

pub fn part1_starts_from_red_test() {
  assert day02.part1("o") == Ok("1")
  assert day02.part1("r") == Ok("6")
}

pub fn rewrite_waypoints_reorders_waypoints_into_rvbgyo_test() {
  assert day02.rewrite_waypoints([
      Red,
      Blue,
      Red,
      Orange,
      Green,
      Yellow,
      Red,
      Violet,
    ])
    == [Red, Red, Red, Violet, Blue, Green, Yellow, Orange]
}

pub fn key_test() {
  assert day02.key(Red) == 0
  assert day02.key(Violet) == 1
  assert day02.key(Blue) == 2
  assert day02.key(Green) == 3
  assert day02.key(Yellow) == 4
  assert day02.key(Orange) == 5
}
