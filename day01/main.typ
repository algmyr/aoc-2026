= Advent of Code 2026 - Day 1

#let input = read("input").split().map(int)
#let freqs = input.fold((:), (acc, x) => {
  let count = acc.at(str(x), default: 0) + 1
  acc.insert(str(x), count)
  acc
})
#let sorted_freqs = freqs.pairs().map((x) => {
  let (k, v) = x
  (v, int(k))
}).sorted().map((x) => x.at(1))

== Part 1
Product of three most common:
#let res = sorted_freqs.slice(-3).product()
#raw(str(res), block: true)

== Part 2
Product of three least common:
#let res = sorted_freqs.slice(0, 3).product()
#raw(str(res), block: true)
