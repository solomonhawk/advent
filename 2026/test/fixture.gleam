import gleam/int
import gleam/string
import simplifile

const fixtures_directory = "test/fixtures"

/// Reads `test/fixtures/dayNN.txt`, panicking if it is missing.
pub fn day(number: Int) -> String {
  load("day" <> string.pad_start(int.to_string(number), to: 2, with: "0"))
}

/// Reads `test/fixtures/<name>.txt`, panicking if it is missing.
pub fn load(name: String) -> String {
  let path = fixtures_directory <> "/" <> name <> ".txt"
  let assert Ok(contents) = simplifile.read(path)
  contents
}
