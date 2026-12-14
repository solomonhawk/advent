import envoy
import gleam/bool
import gleam/result
import gleam/string

pub fn enabled() -> Bool {
  let debug = envoy.get("DEBUG") |> result.map(string.lowercase)
  debug == Ok("1") || debug == Ok("true")
}

// nolint: echo
pub fn log(subject: List(a)) -> Nil {
  use <- bool.guard(when: !enabled(), return: Nil)
  echo subject
  Nil
}
