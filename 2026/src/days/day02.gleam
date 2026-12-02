import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub type Waypoint {
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

pub type State {
  State(current: Waypoint, remaining_waypoints: List(Waypoint), distance: Int)
}

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
  use waypoints <- result.try(parse(input))

  let final_state =
    step(State(current: Red, remaining_waypoints: waypoints, distance: 0))

  Ok(int.to_string(final_state.distance))
}

pub fn part2(_input: String) -> Result(String, String) {
  Error("Not implemented")
}

// --- end entrypoints ---

pub fn parse(input: String) -> Result(List(Waypoint), String) {
  string.trim(input)
  |> string.split("")
  |> list.try_map(parse_waypoint)
}

pub fn parse_waypoint(w: String) -> Result(Waypoint, String) {
  case w {
    "r" -> Ok(Red)
    "o" -> Ok(Orange)
    "y" -> Ok(Yellow)
    "g" -> Ok(Green)
    "b" -> Ok(Blue)
    "v" -> Ok(Violet)
    x -> Error("Invalid waypoint: " <> x)
  }
}

pub fn step(state: State) -> State {
  case state.remaining_waypoints {
    [next_waypoint, ..waypoints] -> {
      step(State(
        current: next_waypoint,
        remaining_waypoints: waypoints,
        distance: state.distance + dist(state.current, next_waypoint),
      ))
    }
    [] -> state
  }
}

pub fn dist(from: Waypoint, to: Waypoint) -> Int {
  { { position(to) - position(from) + 5 } % 6 } + 1
}

pub fn position(w: Waypoint) -> Int {
  case w {
    Red -> 0
    Orange -> 1
    Yellow -> 2
    Green -> 3
    Blue -> 4
    Violet -> 5
  }
}
