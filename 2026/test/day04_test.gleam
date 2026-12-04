import days/day04.{Blue, Green, Illegible, Orange, Red, Violet, Yellow}
import fixture

pub fn part1_is_not_implemented_test() {
  assert day04.part1(fixture.day(4)) == Ok("16")
}

pub fn part2_is_not_implemented_test() {
  assert day04.part2(
      "rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r",
    )
    == Ok("16")
}

pub fn parse_test() {
  assert day04.parse(
      "rgb
?rv
???",
    )
    == Ok([
      [Red, Green, Blue],
      [Illegible, Red, Violet],
      [Illegible, Illegible, Illegible],
    ])
}

pub fn calculate_min_instructions_test() {
  assert day04.calculate_min_instructions([
      Red,
      Green,
      Blue,
      Red,
      Green,
      Blue,
      Red,
      Green,
      Blue,
      Red,
    ])
    == 3

  assert day04.calculate_min_instructions([
      Orange,
      Illegible,
      Illegible,
      Violet,
      Illegible,
      Illegible,
      Illegible,
      Yellow,
    ])
    == 5

  assert day04.calculate_min_instructions([
      Illegible,
      Illegible,
      Blue,
      Green,
      Illegible,
      Violet,
      Illegible,
      Illegible,
    ])
    == 4

  assert day04.calculate_min_instructions([
      Illegible,
      Illegible,
      Blue,
      Illegible,
      Illegible,
      Illegible,
      Illegible,
      Illegible,
    ])
    == 1

  assert day04.calculate_min_instructions([
      Illegible,
      Illegible,
      Illegible,
      Illegible,
      Illegible,
      Illegible,
      Illegible,
    ])
    == 1
}
