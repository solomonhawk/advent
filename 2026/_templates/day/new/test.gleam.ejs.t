---
to: test/day<%= String(day).padStart(2, '0') %>_test.gleam
---
import days/day<%= String(day).padStart(2, '0') %>

pub fn part1_is_not_implemented_test() {
  assert day<%= String(day).padStart(2, '0') %>.part1("") == Error("Not implemented")
}

pub fn part2_is_not_implemented_test() {
  assert day<%= String(day).padStart(2, '0') %>.part2("") == Error("Not implemented")
}
