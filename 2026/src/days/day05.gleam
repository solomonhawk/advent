import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string
import utils/list_extra

pub type Button {
  Val(n: Int)
  Mul(n: Int)
  Div(n: Int)
  Replace(n: Int, m: Int)
  Oct
  Bksp
}

type Pathway =
  List(Button)

// --- entrypoints ---

pub fn part1(input: String) -> Result(String, String) {
  use buttons <- result.try(parse(input))
  use vals <- result.try(pathways(buttons: buttons, up_to: 3) |> group_by())

  vals
  |> dict.keys()
  |> int.sum()
  |> int.to_string()
  |> Ok()
}

pub fn part2(input: String) -> Result(String, String) {
  use buttons <- result.try(parse(input))
  use reached_numbers <- result.try(explore_frontier(buttons))

  reached_numbers
  |> int.sum()
  |> int.to_string()
  |> Ok()
}

// --- end entrypoints ---

pub fn parse(input: String) -> Result(List(Button), String) {
  string.trim(input)
  |> string.split(" ")
  |> list.map(parse_one)
  |> result.all()
}

fn parse_one(sym: String) -> Result(Button, String) {
  let clean =
    sym
    |> string.drop_start(1)
    |> string.drop_end(1)

  case clean {
    "*" <> n -> parse_unary(n, fn(x) { Mul(x) })
    "/" <> n -> parse_unary(n, fn(x) { Div(x) })
    "oct" -> Ok(Oct)
    "bksp" -> Ok(Bksp)
    n -> {
      case string.split_once(n, "->") {
        Ok(#(a, b)) -> parse_binary(a, b, fn(x, y) { Replace(x, y) })
        // nolint: thrown_away_error
        Error(_) -> parse_unary(n, fn(x) { Val(x) })
      }
    }
  }
}

fn parse_unary(n: String, cb: fn(Int) -> Button) -> Result(Button, String) {
  int.parse(n)
  |> result.map(cb)
  // nolint: error_context_lost
  |> result.map_error(fn(_) { "Invalid command" })
}

fn parse_binary(
  n: String,
  m: String,
  cb: fn(Int, Int) -> Button,
) -> Result(Button, String) {
  let left = int.parse(n)
  let right = int.parse(m)

  case left, right {
    Ok(a), Ok(b) -> Ok(cb(a, b))
    _, _ -> Error("Invalid command")
  }
}

fn pathways(buttons buttons: List(Button), up_to n: Int) -> List(Pathway) {
  int.range(1, n + 1, [], fn(acc, i) {
    list.append(acc, list_extra.rfold_cartesian_product(buttons, i))
  })
  |> list.unique()
}

fn explore_frontier(buttons: List(Button)) -> Result(List(Int), String) {
  explore_frontier_impl(buttons: buttons, visited: set.new(), frontier: [0])
}

fn explore_frontier_impl(
  buttons buttons: List(Button),
  visited visited: Set(Int),
  frontier frontier: List(Int),
) -> Result(List(Int), String) {
  // 1. apply all buttons to each of the values we've reached so far,
  //    which produces a new set of reached numbers
  case
    list.flat_map(frontier, fn(f) { list.map(buttons, fn(b) { apply(f, b) }) })
    |> result.all()
    |> result.map(fn(xs) {
      // 2. then  ignore (filter out) duplicates and numbers we've reached before
      list.unique(xs)
      |> list.filter(fn(i) { !set.contains(visited, i) })
    })
  {
    // 4. when no new paths exist, we've exhausted the search
    Ok([]) -> Ok(set.to_list(visited))
    // 3. recurse, exploring new unexplored paths forward
    Ok(next_frontier) ->
      explore_frontier_impl(
        buttons: buttons,
        visited: set.union(visited, set.from_list(next_frontier)),
        frontier: next_frontier,
      )
    Error(e) -> Error(e)
  }
}

pub fn eval(buttons: List(Button)) -> Result(Int, String) {
  list.try_fold(buttons, 0, apply)
}

fn apply(value: Int, button: Button) -> Result(Int, String) {
  let result = case button {
    Val(n) -> Ok(value * 10 + n)
    Mul(n) -> Ok(value * n)
    Div(n) -> Ok(value / n)
    Replace(n, m) ->
      int.to_string(value)
      |> string.replace(int.to_string(n), int.to_string(m))
      |> int.parse()
      |> result.replace_error("Invalid replace")
    Oct ->
      int.to_base8(value) |> int.parse() |> result.replace_error("Invalid oct")
    Bksp -> Ok(value / 10)
  }

  case result {
    // applications that produce numbers with > 4 digits
    // are ignored (returning the original `value`)
    Ok(n) if n > 9999 -> Ok(value)
    Ok(n) -> Ok(n)
    Error(e) -> Error(e)
  }
}

fn group_by(
  pathways: List(Pathway),
) -> Result(Dict(Int, List(Pathway)), String) {
  list.try_fold(pathways, dict.new(), fn(acc, p) {
    eval(p)
    |> result.map(fn(r) {
      dict.upsert(acc, r, fn(v) {
        case v {
          Some(v) -> [p, ..v]
          None -> [p]
        }
      })
    })
  })
}
