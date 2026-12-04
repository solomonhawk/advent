import gleam/int
import gleam/list
import gleam/result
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
  use barcodes <- result.try(parse(input))

  barcodes
  |> list.map(calculate_min_instructions)
  |> int.sum()
  |> int.to_string()
  |> Ok()
}

pub fn part2(input: String) -> Result(String, String) {
  use barcodes <- result.try(parse(input |> string.replace("\n", "")))
  use barcode <- result.try(
    list.first(barcodes) |> result.replace_error("Empty input"),
  )

  barcode
  |> calculate_min_instructions()
  |> int.to_string()
  |> Ok()
}

// --- end entrypoints

pub fn calculate_min_instructions(barcode: Barcode) -> Int {
  case barcode {
    [] -> 0
    _ -> find_period(barcode, 1)
  }
}

fn find_period(barcode: Barcode, chunk_size: Int) -> Int {
  let is_consistent =
    list.sized_chunk(barcode, into: chunk_size)
    |> list.transpose()
    |> list.all(fn(col) {
      list.filter(col, non_wildcard) |> list.unique() |> list.length() <= 1
    })

  case is_consistent {
    True -> chunk_size
    False -> find_period(barcode, chunk_size + 1)
  }
}

pub fn parse(input: String) -> Result(List(Barcode), String) {
  let barcodes =
    string.trim(input)
    |> string.split("\n")
    |> list.map(fn(b) {
      string.to_graphemes(b)
      |> list.map(fn(c) {
        case c {
          "r" -> Red
          "o" -> Orange
          "y" -> Yellow
          "g" -> Green
          "b" -> Blue
          "v" -> Violet
          _ -> Illegible
        }
      })
    })

  case barcodes {
    [] -> Error("Empty input")
    _ -> Ok(barcodes)
  }
}

fn non_wildcard(s: Symbol) -> Bool {
  case s {
    Illegible -> False
    _ -> True
  }
}
