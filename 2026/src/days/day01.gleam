import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

pub fn part1(input: String) -> Result(String, String) {
  case parse(input) {
    Ok(ints) -> {
      group_by(ints)
      |> sort_by_occurrence()
      |> solve()
      |> int.to_string
      |> Ok()
    }
    Error(error) -> Error(error.error)
  }
}

pub fn part2(input: String) -> Result(String, String) {
  case parse(input) {
    Ok(ints) -> {
      group_by(ints)
      |> sort_by_occurrence()
      |> list.reverse()
      |> solve()
      |> int.to_string
      |> Ok()
    }
    Error(error) -> Error(error.error)
  }
}

pub type AOCError {
  ParseError(error: String)
}

pub fn parse(input: String) -> Result(List(Int), AOCError) {
  string.trim(input)
  |> string.split("\n")
  |> list.try_map(parse_line)
}

fn parse_line(line: String) -> Result(Int, AOCError) {
  int.parse(line)
  |> result.replace_error(ParseError("Invalid integer: " <> line))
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

pub fn sort_by_occurrence(grouped: dict.Dict(Int, Int)) -> List(#(Int, Int)) {
  dict.to_list(grouped)
  |> list.sort(fn(a, b) {
    let #(_, count_a) = a
    let #(_, count_b) = b
    int.compare(count_b, count_a)
  })
}

pub fn solve(entries: List(#(Int, Int))) -> Int {
  list.take(entries, 3)
  |> list.map(fn(a) {
    let #(v, _) = a
    v
  })
  |> int.product
}
