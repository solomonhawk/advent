# Advent of Code 2026

Run the commands below from this directory. The project targets Erlang and pins
Gleam, Erlang, and watchexec in `.tool-versions`.

## Setup

With [asdf](https://asdf-vm.com/) installed, add any missing plugins and install
the pinned versions:

```sh
asdf plugin add gleam
asdf plugin add erlang
asdf plugin add watchexec https://github.com/pitch-io/asdf-watchexec.git
asdf install
```

Skip `plugin add` for plugins you already have. The watchexec plugin above
supports both Apple Silicon and x86-64. Building Erlang can take a few minutes
and may require the platform prerequisites listed by the asdf-erlang plugin.

## Puzzle inputs

Log in to [Advent of Code](https://adventofcode.com/), copy the value of the
`session` cookie from your browser, and provide it as `AOC_SESSION`. To avoid
putting it in shell history, enter it interactively in Bash or Zsh:

```sh
printf 'AoC session: '
read -rs AOC_SESSION
printf '\n'
export AOC_SESSION

make input DAY=1
```

The downloader saves `inputs/day01.txt`, and similarly for other days. The
`inputs/` directory and `.env` are gitignored; the cookie is not written to a
file or placed in curl's arguments. Existing inputs are never overwritten.
Failed, empty, redirected, or non-plain-text responses are not saved.

## Running puzzles

```sh
make run DAY=1                 # Both parts
make run DAY=1 PART=2          # One part
make run DAYS="1 2" PART=1     # Several days
gleam run -- --part 2 1 2     # Direct Gleam invocation
```

Days 1 to 3 are registered in [`src/advent_2026.gleam`](src/advent_2026.gleam).
The runner reports missing inputs, unregistered days, and part errors, continues
with other selected days, and exits nonzero if anything fails.

To add another day, copy the shape of
[`src/days/day01.gleam`](src/days/day01.gleam), then import and register the
new module in [`src/advent_2026.gleam`](src/advent_2026.gleam). Each part takes
the complete input string and returns `Result(String, String)`; return `Ok` for
an answer or `Error` for a failure.

## Tests and TDD

```sh
gleam test     # Gleam tests
make test      # Gleam, runner, and downloader tests
make watch     # Rerun all tests on changes
```

Gleeunit discovers public functions ending in `_test` in the `test/` directory.
For example, put day 3 tests in `test/day03_test.gleam`. Add sample inputs
under `test/fixtures/` rather than committing personal puzzle inputs, and load
them with `fixture.day(3)` (`test/fixtures/day03.txt`) or `fixture.load("name")`
(`test/fixtures/name.txt`) from [`test/fixture.gleam`](test/fixture.gleam).

`test/fixtures/day01.txt` is synthetic data for the runner tests, not a puzzle
example.
