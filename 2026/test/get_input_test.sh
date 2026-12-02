#!/usr/bin/env bash
set -euo pipefail

project_dir=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)
input_script="$project_dir/scripts/get-input.sh"
workdir=$(mktemp -d "${TMPDIR:-/tmp}/advent-2026-input-test.XXXXXX")

cleanup() {
  rm -f "$workdir/stdout" "$workdir/stderr" "$workdir/expected" \
    "$workdir/curl-called" "$workdir/curl-url" "$workdir/bin/curl" "$workdir/scripts" \
    "$workdir/inputs/day01.txt" "$workdir/inputs/day02.txt" \
    "$workdir/inputs/day03.txt" "$workdir/inputs/day04.txt" \
    "$workdir/inputs/day05.txt" \
    "$workdir/inputs/day06.txt"
  rmdir "$workdir/bin" "$workdir/inputs" 2>/dev/null || true
  rmdir "$workdir" 2>/dev/null || true
}
trap cleanup EXIT

cd "$workdir"
mkdir bin
ln -s "$project_dir/scripts" scripts
cat >bin/curl <<'EOF'
#!/bin/sh
set -eu
output=
config=
defaults_disabled=false
while [ "$#" -gt 0 ]; do
  case "$1" in
    *"$AOC_SESSION"*) echo "Session appeared in curl arguments" >&2; exit 1 ;;
    --disable) defaults_disabled=true; shift ;;
    --config) config=$2; shift 2 ;;
    --output) output=$2; shift 2 ;;
    https://*) printf '%s\n' "$1" >curl-url; shift ;;
    *) shift ;;
  esac
done
test "$defaults_disabled" = true
test "$config" = -
IFS= read -r header
test "$header" = "header = \"Cookie: session=$AOC_SESSION\""
IFS= read -r user_agent
case "$user_agent" in
  'user-agent = "github.com/solomonhawk/advent'*) ;;
  *) echo "Missing user agent" >&2; exit 1 ;;
esac
test -n "$output"
: >curl-called
if [ "${MOCK_EMPTY:-0}" = 1 ]; then
  : >"$output"
else
  printf 'synthetic input\n' >"$output"
fi
if [ "${MOCK_RACE:-0}" = 1 ]; then
  printf 'another writer\n' >inputs/day06.txt
fi
if [ "${MOCK_CURL_FAILURE:-0}" = 1 ]; then
  exit 22
fi
printf '%s' "${MOCK_RESPONSE:-200 text/plain; charset=utf-8}"
EOF
chmod +x bin/curl

if AOC_SESSION='' bash "$input_script" 1 >stdout 2>stderr; then
  echo "Expected a missing session to fail" >&2
  exit 1
fi
grep -q AOC_SESSION stderr
test ! -e inputs/day01.txt

if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session \
  make --no-print-directory -f "$project_dir/Makefile" input >stdout 2>stderr; then
  echo "Expected a missing DAY to fail" >&2
  exit 1
fi
grep -q 'Usage: make input DAY=1' stderr
test ! -e curl-called

for invalid_day in 0 13 invalid; do
  if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session \
    bash "$input_script" "$invalid_day" >stdout 2>stderr; then
    echo "Expected an invalid day to fail" >&2
    exit 1
  fi
  grep -q 'Day must be a number' stderr
  test ! -e curl-called
done

if PATH="$workdir/bin:$PATH" AOC_SESSION='bad"token' \
  bash "$input_script" 1 >stdout 2>stderr; then
  echo "Expected an invalid session to fail" >&2
  exit 1
fi
grep -q 'invalid characters' stderr
test ! -e curl-called

PATH="$workdir/bin:$PATH" AOC_SESSION='test+/=%-session' \
  make --no-print-directory -f "$project_dir/Makefile" input DAY=01 >stdout 2>stderr
printf 'synthetic input\n' >expected
cmp -s expected inputs/day01.txt
test -f curl-called
grep -Fxq 'https://adventofcode.com/2026/day/1/input' curl-url

rm curl-called
if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session \
  bash "$input_script" 1 >stdout 2>stderr; then
  echo "Expected an existing input to be preserved" >&2
  exit 1
fi
cmp -s expected inputs/day01.txt
test ! -e curl-called

if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session MOCK_CURL_FAILURE=1 \
  bash "$input_script" 2 >stdout 2>stderr; then
  echo "Expected a failed download to fail" >&2
  exit 1
fi
test ! -e inputs/day02.txt

if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session \
  MOCK_RESPONSE='200 text/html; charset=utf-8' \
  bash "$input_script" 3 >stdout 2>stderr; then
  echo "Expected an HTML response to fail" >&2
  exit 1
fi
test ! -e inputs/day03.txt

if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session \
  MOCK_RESPONSE='302 text/plain' \
  bash "$input_script" 4 >stdout 2>stderr; then
  echo "Expected a redirect to fail" >&2
  exit 1
fi
test ! -e inputs/day04.txt

if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session MOCK_EMPTY=1 \
  bash "$input_script" 5 >stdout 2>stderr; then
  echo "Expected an empty response to fail" >&2
  exit 1
fi
test ! -e inputs/day05.txt

if PATH="$workdir/bin:$PATH" AOC_SESSION=test-session MOCK_RACE=1 \
  bash "$input_script" 6 >stdout 2>stderr; then
  echo "Expected a concurrent writer to be preserved" >&2
  exit 1
fi
printf 'another writer\n' >expected
cmp -s expected inputs/day06.txt
test -z "$(find inputs -name '.day*' -print)"

echo "Input download tests passed"
