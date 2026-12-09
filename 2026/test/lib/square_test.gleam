import gleam/dict
import gleam/set
import lib/square

pub fn square_insert_bounds_error_test() {
  let subject = square.new(5)

  assert square.insert(subject, #(0, 6), 0) == Error("Invalid point")
  assert square.insert(subject, #(6, 0), 0) == Error("Invalid point")
  assert square.insert(subject, #(-1, 0), 0) == Error("Invalid point")
  assert square.insert(subject, #(0, -1), 0) == Error("Invalid point")
}

pub fn square_insert_duplicate_error_test() {
  let assert Ok(subject) =
    square.new(5)
    |> square.insert(#(0, 0), 0)

  assert square.insert(subject, #(0, 1), 0) == Error("Duplicate value detected")
}

pub fn square_insert_success_test() {
  let assert Ok(subject) =
    square.new(5)
    |> square.insert(#(0, 0), 0)

  assert square.insert(subject, #(0, 1), 1)
    == Ok(square.Square(
      size: 5,
      data: dict.from_list([#(#(0, 0), 0), #(#(0, 1), 1)]),
      unique_values: set.from_list([0, 1]),
    ))
}

pub fn can_insert_test() {
  let assert Ok(subject) =
    square.new(5)
    |> square.insert(#(0, 0), 0)

  assert square.can_insert(subject, #(0, 0), 1, fn(_) { set.new() }) == True
}
