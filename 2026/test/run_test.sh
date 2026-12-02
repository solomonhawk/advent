#!/usr/bin/env bash
set -euo pipefail

project_dir=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
workdir=$(mktemp -d "${TMPDIR:-/tmp}/advent-2026-run-test.XXXXXX")

cleanup() {
  rm -f "$workdir/bin/gleam" "$workdir/arguments" "$workdir/expected" \
    "$workdir/stdout" "$workdir/stderr" "$workdir/inputs/day01.txt" \
    "$workdir/inputs/day02.txt"
  rmdir "$workdir/bin" "$workdir/inputs" 2>/dev/null || true
  rmdir "$workdir"
}
trap cleanup EXIT

mkdir "$workdir/bin"
cat >"$workdir/bin/gleam" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$@" >"$AOC_TEST_ARGS"
exit "${MOCK_EXIT:-0}"
EOF
chmod +x "$workdir/bin/gleam"

export PATH="$workdir/bin:$PATH"
export AOC_TEST_ARGS="$workdir/arguments"

DAY=01 DAYS='' PART='' bash "$project_dir/scripts/run.sh"
printf '%s\n' run -- 01 >"$workdir/expected"
cmp -s "$workdir/expected" "$workdir/arguments"

DAY='' DAYS='1 2' PART=2 bash "$project_dir/scripts/run.sh"
printf '%s\n' run -- --part 2 1 2 >"$workdir/expected"
cmp -s "$workdir/expected" "$workdir/arguments"

rm "$workdir/arguments"
if DAY=1 DAYS=2 PART='' bash "$project_dir/scripts/run.sh" 2>"$workdir/stderr"; then
  echo "Expected conflicting day selectors to fail" >&2
  exit 1
fi
grep -q 'Use DAY or DAYS' "$workdir/stderr"
test ! -e "$workdir/arguments"

status=0
DAY=1 DAYS='' PART='' MOCK_EXIT=7 bash "$project_dir/scripts/run.sh" || status=$?
test "$status" -eq 7

mkdir "$workdir/inputs"
status=0
(
  cd "$project_dir"
  AOC_TEST_CWD="$workdir" erl -noshell -pa "$project_dir"/build/dev/erlang/*/ebin \
    -eval 'ok = file:set_cwd(os:getenv("AOC_TEST_CWD")), advent_2026:main().' \
    -s init stop -extra --part 2 1 2
) >"$workdir/stdout" 2>"$workdir/stderr" || status=$?
if [[ "$status" -ne 1 ]] ||
  ! grep -Fq 'Day 1: Cannot read inputs/day01.txt:' "$workdir/stderr" ||
  ! grep -Fq 'Day 2: Cannot read inputs/day02.txt:' "$workdir/stderr" ||
  [[ "$(wc -l <"$workdir/stderr")" -ne 2 ]]; then
  echo "Unexpected CLI result (exit $status):" >&2
  cat "$workdir/stderr" >&2
  exit 1
fi

echo "Run shortcut tests passed"
