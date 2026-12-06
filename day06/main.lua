local function _tprint(...)
  -- Print table contents
  local t = { ... }
  local lines = {}
  for i = 1, #t do
    local v = t[i]
    if type(v) == "table" then
      lines[#lines + 1] = "{"
      for k, val in pairs(v) do
        local header = tostring(k) .. " = "
        local val_lines = _tprint(val)
        val_lines[1] = header .. val_lines[1]
        for j = 1, #val_lines do
          lines[#lines + 1] = "  " .. val_lines[j]
        end
      end
      lines[#lines + 1] = "}"
    else
      lines[#lines + 1] = "  " .. tostring(v)
    end
  end
  return lines
end

local function tprint(...)
  local lines = _tprint(...)
  for i = 1, #lines do
    print(lines[i])
  end
end

local function read_input()
  local vertices = {}
  local conn = {}

  function edge(x, y)
    conn[x] = conn[x] or {}
    conn[y] = conn[y] or {}
    conn[x][#conn[x] + 1] = y
    conn[y][#conn[y] + 1] = x
  end

  for line in io.lines() do
    local m = string.gmatch(line, "[0-9]+")
    local x = tonumber(m())
    local ys = {}
    for y in m do
      ys[#ys + 1] = tonumber(y)
    end

    vertices[x] = true
    for _, y in ipairs(ys) do
      vertices[y] = true
      edge(x, y)
    end
  end
  return vertices, conn
end

function explore(conn, start)
  local layers = { start }
  local seen = {}
  for _, v in ipairs(start) do
    seen[v] = true
  end
  while true do
    local next_layer = {}
    for _, v in ipairs(layers[#layers]) do
      for _, w in ipairs(conn[v]) do
        if not seen[w] then
          seen[w] = true
          next_layer[#next_layer + 1] = w
        end
      end
    end

    if #next_layer == 0 then
      break
    end

    layers[#layers + 1] = next_layer
  end
  return layers
end

function distance_map(layers)
  local dmap = {}
  for i, layer in ipairs(layers) do
    for _, v in ipairs(layer) do
      dmap[v] = i - 1
    end
  end
  return dmap
end

local function main()
  local vertices, conn = read_input()

  local corners = {}
  for v, _ in pairs(vertices) do
    if #conn[v] == 2 then
      corners[#corners + 1] = v
    end
  end

  local layers = explore(conn, corners)
  print(layers[#layers][1])

  local dists = distance_map(explore(conn, { corners[1] }))
  local d2 = dists[corners[2]]
  local d3 = dists[corners[3]]
  local d4 = dists[corners[4]]
  if d4 + d2 == d3 then
    corners[4], corners[3] = corners[3], corners[4]
  elseif d4 + d3 == d2 then
    corners[4], corners[2] = corners[2], corners[4]
  end
  -- now corner 4 is opposite 1

  local function reverse(t)
    local res = {}
    for i = #t, 1, -1 do
      res[#res + 1] = t[i]
    end
    return res
  end

  local function reconstruct_grid(conn, tl, dists)
    local start = tl
    local seen = {}

    local function get_only_unseen(v)
      local unseen = {}
      for _, next in ipairs(conn[v]) do
        if not seen[next] then
          unseen[#unseen + 1] = next
        end
      end
      assert(
        #unseen <= 1,
        "Expected at most one unseen neighbor, got " .. #unseen
      )
      return unseen[1]
    end

    local grid = {}
    while start do
      -- Reconstruct row.
      local cur = start
      local row = { cur }
      seen[cur] = true
      while true do
        local cur_d = dists[cur]
        local found_next = nil
        for _, next in ipairs(conn[cur]) do
          local next_d = dists[next]
          if next_d < cur_d and not seen[next] then
            found_next = next
            break
          end
        end
        if not found_next then
          break
        end
        row[#row + 1] = found_next
        seen[found_next] = true
        cur = found_next
      end
      grid[#grid + 1] = reverse(row)

      start = get_only_unseen(start)
    end

    return grid
  end

  local function coord_mapping(grid)
    local mapping = {}
    for y, row in ipairs(grid) do
      for x, v in ipairs(row) do
        mapping[v] = { x = x, y = y }
      end
    end
    return mapping
  end

  local grid = reconstruct_grid(conn, corners[2], dists)
  local coords = coord_mapping(grid)

  tprint(coords[1])
  tprint(coords[2])
  tprint(coords[3])
  tprint(coords[2026])

  local function diff(a, b)
    return { x = a.x - b.x, y = a.y - b.y }
  end
  local function add(a, b)
    return { x = a.x + b.x, y = a.y + b.y }
  end
  local function pteq(a, b)
    return a.x == b.x and a.y == b.y
  end

  local dp12 = diff(coords[2], coords[1])
  local real_p1 = { x = 47, y = 30 }
  local real_p2 = { x = 29, y = 59 }
  local real_p3 = { x = 56, y = 35 }
  local real_dp12 = diff(real_p2, real_p1)

  local mappings = {
    function(p)
      return { x = p.x, y = p.y }
    end,
    function(p)
      return { x = p.x, y = -p.y }
    end,
    function(p)
      return { x = -p.x, y = p.y }
    end,
    function(p)
      return { x = -p.x, y = -p.y }
    end,
    function(p)
      return { x = p.y, y = p.x }
    end,
    function(p)
      return { x = p.y, y = -p.x }
    end,
    function(p)
      return { x = -p.y, y = p.x }
    end,
    function(p)
      return { x = -p.y, y = -p.x }
    end,
  }

  local the_mapping = nil
  for _, map in ipairs(mappings) do
    local mapped_dp12 = map(dp12)
    if pteq(mapped_dp12, real_dp12) then
      print("Found mapping for dx, dy:", mapped_dp12.x, mapped_dp12.y)
      the_mapping = map
    end
  end
  if not the_mapping then
    error "No mapping found for dx, dy"
  end

  local function transform(p, q, real_p, map)
    local delta = diff(q, p)
    local res = add(real_p, map(delta))
    return res
  end

  -- Sanity check
  tprint("Computed:", transform(coords[1], coords[2], real_p1, the_mapping))
  tprint("Expected:", real_p2)
  tprint("Computed:", transform(coords[1], coords[3], real_p1, the_mapping))
  tprint("Expected:", real_p3)
  tprint("Computed:", transform(coords[1], coords[2026], real_p1, the_mapping))
end

main()
