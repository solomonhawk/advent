import utils/list_extra

pub fn cartesian_product_returns_empty_list_if_empty_input_test() {
  assert list_extra.cartesian_product([]) == []
}

pub fn cartesian_product_with_single_item_returns_single_tuple_test() {
  assert list_extra.cartesian_product([1]) == [#(1, 1)]
}

pub fn cartesian_product_with_multiple_item_returns_correct_product_test() {
  assert list_extra.cartesian_product([1, 2])
    == [#(1, 1), #(1, 2), #(2, 1), #(2, 2)]
}
