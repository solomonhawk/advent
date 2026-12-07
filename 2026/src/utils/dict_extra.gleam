import gleam/dict
import gleam/io
import gleam/list
import gleam/string

pub fn dump_dict(d: dict.Dict(k, v)) -> dict.Dict(k, v) {
  d
  |> dict.to_list
  |> list.each(fn(pair) {
    io.println(string.inspect(pair.0) <> " => " <> string.inspect(pair.1))
  })
  d
}
