import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order
import gleam/pair
import gleam/result
import gleam/string

pub type AOCDirection {
  Asc
  Desc
}

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
  solve(input, Desc)
}

pub fn part2(input: String) -> Result(String, String) {
  solve(input, Asc)
}

// --- end entrypoints ---

fn solve(input: String, order: AOCDirection) -> Result(String, String) {
  use ints <- result.try(parse(input))

  group_by(ints)
  |> sort_by_occurrence(order)
  |> compute_product()
  |> int.to_string
  |> Ok
}

pub fn parse(input: String) -> Result(List(Int), String) {
  string.trim(input)
  |> string.split("\n")
  |> list.try_map(parse_line)
}

fn parse_line(line: String) -> Result(Int, String) {
  int.parse(line)
  |> result.replace_error("Invalid integer: " <> line)
}

pub fn group_by(ints: List(Int)) -> dict.Dict(Int, Int) {
  list.fold(ints, dict.new(), fn(acc, int) {
    dict.upsert(acc, int, fn(v) {
      case v {
        Some(n) -> n + 1
        None -> 1
      }
    })
  })
}

pub fn sort_by_occurrence(
  grouped grouped: dict.Dict(Int, Int),
  in direction: AOCDirection,
) -> List(#(Int, Int)) {
  let compare = case direction {
    Asc -> int.compare
    Desc -> order.reverse(int.compare)
  }

  dict.to_list(grouped)
  |> list.sort(fn(a, b) {
    let #(num_a, count_a) = a
    let #(num_b, count_b) = b

    order.break_tie(
      in: compare(count_a, count_b),
      with: int.compare(num_a, num_b),
    )
  })
}

pub fn compute_product(entries: List(#(Int, Int))) -> Int {
  list.take(entries, 3)
  |> list.map(pair.first)
  |> int.product
}
