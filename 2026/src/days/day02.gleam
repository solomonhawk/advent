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

pub fn part2(input: String) -> Result(String, String) {
  use waypoints <- result.try(parse(input))

  let optimized_waypoints = rewrite_waypoints(waypoints)

  let final_state =
    step(State(
      current: Red,
      remaining_waypoints: optimized_waypoints,
      distance: 0,
    ))

  Ok(int.to_string(final_state.distance))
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
        distance: state.distance + dist(from: state.current, to: next_waypoint),
      ))
    }
    [] -> state
  }
}

pub fn dist(from from: Waypoint, to to: Waypoint) -> Int {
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

pub fn rewrite_waypoints(waypoints: List(Waypoint)) -> List(Waypoint) {
  waypoints
  |> list.sort(fn(a, b) { int.compare(key(a), key(b)) })
}

// calculate a sort key for a waypoint, sorting Red first, then the remaining waypoints in reverse order (Violet, Blue, Green, Yellow, Orange)
pub fn key(a: Waypoint) -> Int {
  { 6 - position(a) } % 6
}
