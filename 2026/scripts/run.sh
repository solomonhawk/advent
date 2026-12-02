#!/usr/bin/env bash
set -euo pipefail

day=${DAY:-}
days=${DAYS:-}
part=${PART:-}

if [[ -n "$day" && -n "$days" ]]; then
  echo "Use DAY or DAYS, not both." >&2
  exit 1
fi

set -f
if [[ -n "$days" ]]; then
  # DAYS is a whitespace-separated list, not a filename pattern.
  # shellcheck disable=SC2086
  set -- $days
elif [[ -n "$day" ]]; then
  set -- "$day"
else
  set --
fi

if [[ -n "$part" ]]; then
  set -- --part "$part" "$@"
fi

exec gleam run -- "$@"
