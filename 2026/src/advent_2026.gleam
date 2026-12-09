import advent_2026/runner.{type Outcome, DayError, PartResult}
import argv
import days/day01
import days/day02
import days/day03
import days/day04
import days/day05
import days/day06
import gleam/int
import gleam/io
import gleam/list

pub fn main() -> Nil {
  case runner.parse(argv.load().arguments) {
    Error(message) -> {
      io.println_error(message)
      io.println_error("Usage: gleam run -- [--part 1|2] DAY [DAY ...]")
      halt(1)
    }
    Ok(selection) -> {
      let puzzles = [
        #(1, runner.Puzzle(day01.part1, day01.part2)),
        #(2, runner.Puzzle(day02.part1, day02.part2)),
        #(3, runner.Puzzle(day03.part1, day03.part2)),
        #(4, runner.Puzzle(day04.part1, day04.part2)),
        #(5, runner.Puzzle(day05.part1, day05.part2)),
        #(6, runner.Puzzle(day06.part1, day06.part2)),
      ]
      let outcomes = runner.run(selection, "inputs", puzzles, print_outcome)
      case list.any(outcomes, has_error) {
        True -> halt(1)
        False -> Nil
      }
    }
  }
}

fn print_outcome(outcome: Outcome) -> Nil {
  case outcome {
    DayError(day, message) ->
      io.println_error("Day " <> int.to_string(day) <> ": " <> message)
    PartResult(day, part, result) -> {
      let label =
        "Day "
        <> int.to_string(day)
        <> " part "
        <> int.to_string(runner.part_number(part))
        <> ": "
      case result {
        Ok(answer) -> io.println(label <> answer)
        Error(message) -> io.println_error(label <> message)
      }
    }
  }
}

fn has_error(outcome: Outcome) -> Bool {
  case outcome {
    DayError(_, _) | PartResult(_, _, Error(_)) -> True
    PartResult(_, _, Ok(_)) -> False
  }
}

@external(erlang, "erlang", "halt")
fn halt(code: Int) -> Nil
