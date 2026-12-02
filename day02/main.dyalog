in ← ⊃⊃⎕NGET '/dev/stdin' 1
part1 ← {
  x ← ¯2-/ 1,'roygbv' ⍳ ⍵
  +/ x + 6×x≤0
}
⎕ ← part1 in

part2 ← {
  u ← ∪ ⍵
  order ← 'rvbgyo'
  x ← order ⍳ u
  (part1 order[x[⍋x]]) + 6×((≢in) - (≢u))
}
⎕ ← part2 in
