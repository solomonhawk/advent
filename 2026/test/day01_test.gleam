import days/day01
import gleam/dict

pub fn parse_trims_input_and_parses_integers_test() {
  assert day01.parse("1\n2\n3\n") == Ok([1, 2, 3])
}

pub fn parse_returns_parse_error_with_invalid_input_test() {
  assert day01.parse("1\nabc\n3\n") == Error("Invalid integer: abc")
}

pub fn group_by_counts_ints_by_occurrences_test() {
  assert day01.group_by([1, 2, 2, 3, 3, 3])
    == dict.from_list([#(1, 1), #(2, 2), #(3, 3)])
}

pub fn sort_by_occurrence_sorts_according_to_dict_values_test() {
  let input = dict.from_list([#(2, 2), #(1, 1), #(3, 3)])

  assert day01.sort_by_occurrence(input, day01.Desc)
    == [#(3, 3), #(2, 2), #(1, 1)]

  assert day01.sort_by_occurrence(input, day01.Asc)
    == [#(1, 1), #(2, 2), #(3, 3)]
}

pub fn compute_product_computes_top_3_product_test() {
  assert day01.compute_product([#(5, 5), #(4, 4), #(3, 3), #(2, 2), #(1, 1)])
    == 60
}
