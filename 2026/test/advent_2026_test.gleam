import advent_2026/runner
import gleam/string
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn one_day_runs_both_parts_by_default_test() {
  assert runner.parse(["1"])
    == Ok(runner.Selection([1], [runner.Part1, runner.Part2]))
}

pub fn several_days_can_run_a_single_part_test() {
  assert runner.parse(["1", "2", "--part", "2"])
    == Ok(runner.Selection([1, 2], [runner.Part2]))
}

pub fn repeated_days_run_once_test() {
  assert runner.parse(["2", "1", "2"])
    == Ok(runner.Selection([2, 1], [runner.Part1, runner.Part2]))
}

pub fn invalid_day_and_part_selections_are_rejected_test() {
  assert runner.parse([]) == Error("Provide at least one day")
  assert runner.parse(["0"]) == Error("Day must be a number from 1 to 12")
  assert runner.parse(["13"]) == Error("Day must be a number from 1 to 12")
  assert runner.parse(["1", "--part", "3"]) == Error("Part must be 1 or 2")
  assert runner.parse(["1", "--part"]) == Error("Part must be 1 or 2")
  assert runner.parse(["1", "--part", "1", "--part", "2"])
    == Error("Specify --part only once")
}

pub fn missing_input_reports_its_path_test() {
  let assert [runner.DayError(1, message)] =
    runner.run(
      runner.Selection([1], [runner.Part1]),
      "test/no-such-directory",
      [#(1, sample_puzzle())],
      ignore,
    )

  assert string.contains(message, "test/no-such-directory/day01.txt")
  assert string.contains(message, "make input DAY=1")
}

pub fn selected_part_receives_the_entire_input_test() {
  let assert [runner.PartResult(1, runner.Part2, Ok(answer))] =
    runner.run(
      runner.Selection([1], [runner.Part2]),
      "test/fixtures",
      [#(1, sample_puzzle())],
      ignore,
    )

  assert answer == "second: synthetic input\n"
}

pub fn a_missing_entrypoint_does_not_prevent_later_days_from_running_test() {
  assert runner.run(
      runner.Selection([2, 1], [runner.Part1, runner.Part2]),
      "test/fixtures",
      [#(1, sample_puzzle())],
      ignore,
    )
    == [
      runner.DayError(2, "No puzzle entrypoint registered"),
      runner.PartResult(1, runner.Part1, Ok("first: synthetic input\n")),
      runner.PartResult(1, runner.Part2, Ok("second: synthetic input\n")),
    ]
}

pub fn a_failed_part_does_not_prevent_the_other_part_from_running_test() {
  let puzzle = runner.Puzzle(fn(_) { Error("failed") }, fn(input) { Ok(input) })

  assert runner.run(
      runner.Selection([1], [runner.Part1, runner.Part2]),
      "test/fixtures",
      [#(1, puzzle)],
      ignore,
    )
    == [
      runner.PartResult(1, runner.Part1, Error("failed")),
      runner.PartResult(1, runner.Part2, Ok("synthetic input\n")),
    ]
}

fn ignore(_outcome: runner.Outcome) -> Nil {
  Nil
}

fn sample_puzzle() -> runner.Puzzle {
  runner.Puzzle(fn(input) { Ok("first: " <> input) }, fn(input) {
    Ok("second: " <> input)
  })
}
