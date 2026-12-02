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
      Error(_) -> [
        report(DayError(day, "No puzzle entrypoint registered"), on_outcome),
      ]
      Ok(puzzle) -> {
        let path =
          input_directory
          <> "/day"
          <> string.pad_start(int.to_string(day), to: 2, with: "0")
          <> ".txt"

        case simplifile.read(path) {
          Error(simplifile.Enoent) -> [
            report(
              DayError(
                day,
                "Cannot read "
                  <> path
                  <> ": no such file. Run `make input DAY="
                  <> int.to_string(day)
                  <> "`.",
              ),
              on_outcome,
            ),
          ]
          Error(error) -> [
            report(
              DayError(
                day,
                "Cannot read "
                  <> path
                  <> ": "
                  <> simplifile.describe_error(error),
              ),
              on_outcome,
            ),
          ]
          Ok(input) ->
            list.map(selection.parts, fn(part) {
              let result = case part {
                Part1 -> puzzle.part1(input)
                Part2 -> puzzle.part2(input)
              }
              report(PartResult(day, part, result), on_outcome)
            })
        }
      }
    }
  })
}

fn report(outcome: Outcome, on_outcome: fn(Outcome) -> Nil) -> Outcome {
  on_outcome(outcome)
  outcome
}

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
