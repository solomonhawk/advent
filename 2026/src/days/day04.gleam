import gleam/int
import gleam/list
import gleam/string

pub type Barcode =
  List(Symbol)

pub type Symbol {
  Illegible
  Red
  Orange
  Yellow
  Green
  Blue
  Violet
}

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
  parse(input)
  |> list.map(calculate_min_instructions)
  |> int.sum()
  |> int.to_string()
  |> Ok()
}

pub fn part2(_input: String) -> Result(String, String) {
  Error("Not implemented")
}

// --- end entrypoints

pub fn calculate_min_instructions(barcode: Barcode) -> Int {
  case barcode {
    [] -> 0
    _ -> calculate_min_instructions_internal(barcode, 1)
  }
}

pub fn calculate_min_instructions_internal(
  barcode: Barcode,
  chunk_size: Int,
) -> Int {
  let is_min =
    list.sized_chunk(barcode, into: chunk_size)
    |> list.transpose()
    |> list.map(fn(col) {
      list.filter(col, non_wildcard) |> list.unique() |> list.length()
    })
    |> list.all(fn(len) { len <= 1 })

  case is_min {
    True -> chunk_size
    False -> calculate_min_instructions_internal(barcode, chunk_size + 1)
  }
}

pub fn parse(input: String) -> List(Barcode) {
  string.trim(input)
  |> string.split("\n")
  |> list.map(fn(b) {
    string.split(b, "")
    |> list.filter_map(fn(c) {
      case c {
        "r" -> Ok(Red)
        "o" -> Ok(Orange)
        "y" -> Ok(Yellow)
        "g" -> Ok(Green)
        "b" -> Ok(Blue)
        "v" -> Ok(Violet)
        _ -> Ok(Illegible)
      }
    })
  })
}

fn non_wildcard(s: Symbol) -> Bool {
  case s {
    Illegible -> False
    _ -> True
  }
}
