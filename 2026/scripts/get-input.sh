#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
  echo "Usage: make input DAY=1" >&2
  exit 1
fi

case "$1" in
  0[1-9]) day=${1#0} ;;
  [1-9] | 1[0-2]) day=$1 ;;
  *) echo "Day must be a number from 1 to 12." >&2; exit 1 ;;
esac

destination=$(printf 'inputs/day%02d.txt' "$day")
if [ -e "$destination" ] || [ -L "$destination" ]; then
  echo "$destination already exists; refusing to overwrite it." >&2
  exit 1
fi

if [ -z "${AOC_SESSION:-}" ]; then
  echo "Set AOC_SESSION to your Advent of Code session cookie." >&2
  exit 1
fi

case "$AOC_SESSION" in
  *[!a-zA-Z0-9._~+/%=-]*)
    echo "AOC_SESSION contains invalid characters." >&2
    exit 1
    ;;
esac

umask 077
mkdir -p inputs
temporary=$(mktemp "inputs/.day${day}.XXXXXX")
trap 'rm -f "$temporary"' EXIT
trap 'exit 1' HUP INT TERM

# Keep the session cookie out of curl's command-line arguments.
if response=$(
  printf 'header = "Cookie: session=%s"\nuser-agent = "%s"\n' \
    "$AOC_SESSION" "github.com/solomonhawk/advent/tree/main/2026/scripts/get-input.sh" |
    curl --disable --silent --show-error --fail --proto '=https' --max-time 30 \
      --config - --output "$temporary" --write-out '%{http_code} %{content_type}' \
      "https://adventofcode.com/2026/day/$day/input"
); then
  :
else
  echo "Download failed; input was not saved." >&2
  exit 1
fi

case "$response" in
  '200 text/plain' | '200 text/plain;'*) ;;
  *) echo "Unexpected input response ($response); input was not saved." >&2; exit 1 ;;
esac

if [ ! -s "$temporary" ]; then
  echo "The input response was empty; input was not saved." >&2
  exit 1
fi

if ! ln "$temporary" "$destination"; then
  echo "Could not save $destination; it may already exist." >&2
  exit 1
fi
echo "Saved $destination"
