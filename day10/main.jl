using DataStructures

function solve(grid)
  grid = stack(grid; dims=1)
  distances = fill(typemax(Int), size(grid))
  starts = Tuple.(findall(==('@'), grid))
  targets = Tuple.(findall(==('S'), grid))

  for (i, j) in targets
    distances[i, j] = 0
  end

  order = copy(targets)
  while !isempty(order)
    i, j = popfirst!(order)
    for (di, dj) in ((-1, 0), (1, 0), (0, -1), (0, 1))
      ni, nj = i + di, j + dj
      if grid[ni, nj] != '#' && distances[ni, nj] == typemax(Int)
        distances[ni, nj] = distances[i, j] + 1
        push!(order, (ni, nj))
      end
    end
  end

  part1 = sum(distances[i, j] for (i, j) in starts)

  part2 = 0

  function heuristic(points)
    return maximum(distances[i, j] for (i, j) in points)
  end

  heap = [(heuristic(starts), 0, starts)]
  visited = Set{Vector{Tuple{Int, Int}}}()
  while !isempty(heap)
    h, dist, points = heappop!(heap)
    if all(distances[i, j] == 0 for (i, j) in points)
      part2 = dist
      break
    end
    if points in visited
      continue
    end
    push!(visited, points)

    for (di, dj) in ((-1, 0), (1, 0), (0, -1), (0, 1))
      new_points = [grid[i + di, j + dj] != '#' ? (i + di, j + dj) : (i, j) for (i, j) in points]
      if new_points ∉ visited
        heappush!(heap, (dist + heuristic(new_points), dist + 1, new_points))
      end
    end
  end

  return part1, part2
end

function main()
  grids = (
    readchomp(stdin)
    |> s -> split(s, "\n\n")
    |> chunks -> map(split, chunks)
  )

  part1 = 1
  part2 = 1
  for grid in grids
    res1, res2 = solve(grid)
    part1 *= res1
    part2 *= res2
  end
  println("Part 1: ", part1)
  println("Part 2: ", part2)
end

main()
