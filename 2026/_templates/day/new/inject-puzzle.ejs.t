---
to: src/advent_2026.gleam
inject: true
before: "^      \\]$"
skip_if: "runner.Puzzle\\(day<%= String(day).padStart(2, '0') %>\\.part1"
---
        #(<%= Number(day) %>, runner.Puzzle(day<%= String(day).padStart(2, '0') %>.part1, day<%= String(day).padStart(2, '0') %>.part2)),
