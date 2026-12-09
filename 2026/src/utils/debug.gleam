import envoy
import gleam/result
import gleam/string

pub fn enabled() -> Bool {
  let debug = envoy.get("DEBUG") |> result.map(string.lowercase)
  debug == Ok("1") || debug == Ok("true")
}
