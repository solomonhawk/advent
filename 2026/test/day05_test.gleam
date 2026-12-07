import days/day05.{Bksp, Div, Mul, Oct, Replace, Val}
import fixture

pub fn part1_test() {
  assert day05.part1("[9] [*9] [/2] [1->9] [oct] [bksp]") == Ok("4268")
}

pub fn part2_test() {
  assert day05.part2("[9] [*9] [/2] [1->9] [oct] [bksp]") == Ok("35332647")
}

pub fn parse_test() {
  assert day05.parse(fixture.day(5))
    == Ok([Val(9), Mul(9), Div(2), Replace(1, 9), Oct, Bksp])
}

pub fn eval_test() {
  assert day05.eval([Val(9), Oct, Bksp]) == Ok(1)
  assert day05.eval([Val(9), Div(2), Mul(9)]) == Ok(36)
  assert day05.eval([Val(9), Mul(9), Replace(1, 9)]) == Ok(89)
  assert day05.eval([Val(9), Mul(9), Val(9)]) == Ok(819)
  assert day05.eval([Val(9), Val(9), Mul(9)]) == Ok(891)
  assert day05.eval([Val(9), Val(9), Val(9)]) == Ok(999)
}
