import days/day06
import fixture

pub fn part1_test() {
  assert day06.part1(fixture.day(6)) == Ok("6")
}

pub fn part2_test() {
  // the sample data and real puzzle have different part 2 params - namely the target ID to search for
  assert day06.part2(fixture.day(6)) == Error("ID: 2026 not found")
}
