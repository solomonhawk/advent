import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

pub fn part1(input: String) -> Result(String, String) {
  case parse(input) {
    Ok(ints) -> {
      ints
      |> group_by()
      |> sort_by_occurrence()
      |> solve()
      |> int.to_string
      |> Ok()
    }
    Error(error) -> Error(error.error)
  }
}

pub fn part2(_input: String) -> Result(String, String) {
  Error("Not implemented")
}

pub type AOCError {
  ParseError(error: String)
}

pub fn parse(input: String) -> Result(List(Int), AOCError) {
  input
  |> string.trim()
  |> string.split("\n")
  |> list.try_map(int.parse)
  |> result.map_error(fn(_) { ParseError("Invalid integer") })
}

pub fn group_by(ints: List(Int)) -> dict.Dict(Int, Int) {
  ints
  |> list.fold(dict.new(), fn(acc, int) {
    dict.upsert(acc, int, fn(v) {
      case v {
        Some(n) -> n + 1
        None -> 1
      }
    })
  })
}

pub fn sort_by_occurrence(grouped: dict.Dict(Int, Int)) -> List(#(Int, Int)) {
  grouped
  |> dict.to_list()
  |> list.sort(fn(a, b) {
    let #(_, count_a) = a
    let #(_, count_b) = b
    int.compare(count_b, count_a)
  })
}

pub fn solve(entries: List(#(Int, Int))) -> Int {
  entries
  |> list.take(3)
  |> list.map(fn(a) {
    let #(v, _) = a
    v
  })
  |> int.product
}
