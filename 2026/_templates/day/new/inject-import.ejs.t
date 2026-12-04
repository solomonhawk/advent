---
to: src/advent_2026.gleam
inject: true
before: "^import gleam/int$"
skip_if: "import days/day<%= String(day).padStart(2, '0') %>"
eof_last: false
---
import days/day<%= String(day).padStart(2, '0') %>
