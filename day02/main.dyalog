part1 ← { +/ 1+6|¯1+ ¯2-/ 1,'roygbv' ⍳ ⍵ }
part2 ← { (part1 u) + 6×(≢⍵) - ≢u ← 'rvbgyo' ∩ ⍵ }

in ← ⊃⊃⎕NGET '/dev/stdin' 1
⎕ ← (part1, part2) in
