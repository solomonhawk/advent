import gleam/int
import gleam/list
import gleam/string
import simplifile

pub type Part {
  Part1
  Part2
}

pub type Selection {
  Selection(days: List(Int), parts: List(Part))
}

pub type Puzzle {
  Puzzle(
    part1: fn(String) -> Result(String, String),
    part2: fn(String) -> Result(String, String),
  )
}

pub type Outcome {
  DayError(day: Int, message: String)
  PartResult(day: Int, part: Part, result: Result(String, String))
}

pub fn part_number(part: Part) -> Int {
  case part {
    Part1 -> 1
    Part2 -> 2
  }
}

// nolint: stringly_typed_error -- messages are user-facing CLI text asserted in tests
pub fn parse(arguments: List(String)) -> Result(Selection, String) {
  parse_arguments(arguments, [], [Part1, Part2], False)
}

pub fn run(
  selection: Selection,
  input_directory: String,
  puzzles: List(#(Int, Puzzle)),
  on_outcome: fn(Outcome) -> Nil,
) -> List(Outcome) {
  list.flat_map(selection.days, fn(day) {
    case list.key_find(puzzles, day) {
      // nolint: thrown_away_error -- key_find only fails with Nil, so nothing is lost
      Error(_) -> [
        report(DayError(day, "No puzzle entrypoint registered"), on_outcome),
      ]
      Ok(puzzle) ->
        run_day(day, puzzle, selection.parts, input_directory, on_outcome)
    }
  })
}

fn run_day(
  day: Int,
  puzzle: Puzzle,
  parts: List(Part),
  input_directory: String,
  on_outcome: fn(Outcome) -> Nil,
) -> List(Outcome) {
  let path =
    input_directory
    <> "/day"
    <> string.pad_start(int.to_string(day), to: 2, with: "0")
    <> ".txt"

  case simplifile.read(path) {
    Ok(input) ->
      list.map(parts, fn(part) {
        let result = case part {
          Part1 -> puzzle.part1(input)
          Part2 -> puzzle.part2(input)
        }
        report(PartResult(day, part, result), on_outcome)
      })
    Error(error) -> [
      report(DayError(day, read_error_message(day:, path:, error:)), on_outcome),
    ]
  }
}

fn read_error_message(
  day day: Int,
  path path: String,
  error error: simplifile.FileError,
) -> String {
  case error {
    simplifile.Enoent ->
      "Cannot read "
      <> path
      <> ": no such file. Run `make input DAY="
      <> int.to_string(day)
      <> "`."
    _ -> "Cannot read " <> path <> ": " <> simplifile.describe_error(error)
  }
}

fn report(outcome: Outcome, on_outcome: fn(Outcome) -> Nil) -> Outcome {
  on_outcome(outcome)
  outcome
}

// nolint: stringly_typed_error, label_possible -- private recursive helper behind parse
fn parse_arguments(
  arguments: List(String),
  days: List(Int),
  parts: List(Part),
  part_selected: Bool,
) -> Result(Selection, String) {
  case arguments {
    [] ->
      case days {
        [] -> Error("Provide at least one day")
        _ -> Ok(Selection(list.unique(list.reverse(days)), parts))
      }
    ["--part", part, ..rest] ->
      case part_selected, part {
        False, "1" -> parse_arguments(rest, days, [Part1], True)
        False, "2" -> parse_arguments(rest, days, [Part2], True)
        True, _ -> Error("Specify --part only once")
        _, _ -> Error("Part must be 1 or 2")
      }
    ["--part"] -> Error("Part must be 1 or 2")
    [raw_day, ..rest] ->
      case int.parse(raw_day) {
        Ok(day) if day >= 1 && day <= 12 ->
          parse_arguments(rest, [day, ..days], parts, part_selected)
        _ -> Error("Day must be a number from 1 to 12")
      }
  }
}
