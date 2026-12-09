import haxe.io.Eof;
import haxe.Int64;

using StringTools;

inline final N = 8;
inline final S = 4;
inline final W = 2;
inline final E = 1;

class Point {
  public var x: Int;
  public var y: Int;

  public function new(x: Int, y: Int) {
    this.x = x;
    this.y = y;
  }
  
  public function shift(dir: Int): Point {
    if (dir == N) return new Point(x, y-1);
    if (dir == S) return new Point(x, y+1);
    if (dir == W) return new Point(x-1, y);
    if (dir == E) return new Point(x+1, y);
    return this;
  }
}

function parseCell(c: Int): Int {
  switch c {
    case "|".code: return N | S;
    case "-".code: return W | E;
    case "J".code: return N | W;
    case "L".code: return N | E;
    case "7".code: return S | W;
    case "F".code: return S | E;
    case "#".code: return 0;
    default: return N | S | W | E;
  }
}

final TILES = [
    "#", //  0: none
    "╶", //  1: E
    "╴", //  2: W
    "─", //  3: W|E
    "╷", //  4: S
    "┌", //  5: S|E
    "┐", //  6: S|W
    "┬", //  7: S|W|E
    "╵", //  8: N
    "└", //  9: N|E
    "┘", // 10: N|W
    "┴", // 11: N|W|E
    "│", // 12: N|S
    "├", // 13: N|S|E
    "┤", // 14: N|S|W
    "┼", // 15: N|S|W|E
];

function printGrid(edges: GridEdges) {
  for (y in 0...edges.height) {
    var line = "";
    for (x in 0...edges.width) {
      var p = new Point(x, y);
      if (edges.count(p, WALL) == 4) {
        line += "#";
        continue;
      }
      var cell = 0;
      var has_pipe = edges.count(p, PIPE) == 2;
      if (edges.get(p, N) == PIPE) cell |= N;
      if (edges.get(p, S) == PIPE) cell |= S;
      if (edges.get(p, W) == PIPE) cell |= W;
      if (edges.get(p, E) == PIPE) cell |= E;
      if (has_pipe) {
        line += TILES[cell];
      } else {
        line += ".";
      }
    }
    Sys.println(line);
  }
}

function printEdgeGrid(edges: GridEdges) {
  for (y in 0...edges.height) {
    var first = "+";
    for (x in 0...edges.width) {
      var p = new Point(x, y);
      if (edges.get(p, N) == PIPE) {
        first += "P+";
      } else if (edges.get(p, N) == WALL) {
        first += "W+";
      } else {
        first += "-+";
      }
    }
    var second = "";
    for (x in 0...edges.width) {
      var p = new Point(x, y);
      if (edges.get(p, W) == PIPE) {
        second += "P";
      } else if (edges.get(p, W) == WALL) {
        second += "W";
      } else {
        second += "|";
      }
      second += " ";
    }
    if (edges.get(new Point(edges.width-1, y), E) == PIPE) {
      second += "P";
    } else if (edges.get(new Point(edges.width-1, y), E) == WALL) {
      second += "W";
    } else {
      second += "|";
    }
    Sys.println(first);
    Sys.println(second);
  }
  var last = "+";
  for (x in 0...edges.width) {
    var p = new Point(x, edges.height-1);
    if (edges.get(p, S) == PIPE) {
      last += "P+";
    } else if (edges.get(p, S) == WALL) {
      last += "W+";
    } else {
      last += "-+";
    }
  }
  Sys.println(last);
}

class UnionOp {
  public var large: Int;
  public var small: Int;
  public var oldLargeSize: Int;

  public function new(large: Int, small: Int, oldLargeSize: Int) {
    this.large = large;
    this.small = small;
    this.oldLargeSize = oldLargeSize;
  }
}
  

class DSU {
  public var parent: Array<Int>;
  public var size: Array<Int>;
  public var ops: Array<UnionOp>;
  public var height: Int;
  public var width: Int;

  public function new(height: Int, width: Int) {
    var n = height * width;
    parent = [for (i in 0...n) i];
    size = [for (i in 0...n) 1];
    ops = new Array<UnionOp>();
    this.height = height;
    this.width = width;
  }

  public function ix(p: Point): Int {
    return p.x * height + p.y;
  }

  private function _find(x: Int): Int {
    if (parent[x] != x) {
      return _find(parent[x]);
    }
    return parent[x];
  }

  public function find(p: Point): Int {
    return _find(ix(p));
  }

  public function connected(p: Point, q: Point): Bool {
    return find(p) == find(q);
  }

  public function union(p: Point, q: Point): Bool {
    var rootX = find(p);
    var rootY = find(q);
    if (rootX == rootY) return false;
    if (size[rootX] < size[rootY]) {
      parent[rootX] = rootY;
      ops.push(new UnionOp(rootY, rootX, size[rootY]));
      size[rootY] += size[rootX];
    } else {
      parent[rootY] = rootX;
      ops.push(new UnionOp(rootX, rootY, size[rootX]));
      size[rootX] += size[rootY];
    }
    return true;
  }

  public function undo(): Bool {
    if (ops.length == 0) return false;
    var p = ops.pop();
    parent[p.small] = p.small;
    size[p.large] = p.oldLargeSize;
    return true;
  }
}

function dumpDSU(dsu: DSU, height: Int, width: Int) {
  for (y in 0...height) {
    for (x in 0...width) {
      var p = new Point(x, y);
      Sys.print(dsu.find(p) + " ");
    }
    Sys.println("");
  }
}

inline final UNKNOWN = 0;
inline final PIPE    = 1;
inline final WALL    = 2;

class GridEdges {
  public var h_edges: Array<Array<Int>>;
  public var v_edges: Array<Array<Int>>;
  public var height: Int;
  public var width: Int;

  public function new(height: Int, width: Int) {
    this.height = height;
    this.width = width;
    h_edges = [for (y in 0...height) [for (x in 0...width+1) UNKNOWN]];
    v_edges = [for (y in 0...height+1) [for (x in 0...width) UNKNOWN]];

    for (y in 0...height) {
      h_edges[y][0] = WALL;
      h_edges[y][width] = WALL;
    }
    for (x in 0...width) {
      v_edges[0][x] = WALL;
      v_edges[height][x] = WALL;
    }
  }

  public function set(p: Point, dir: Int, value: Int) {
    if (dir == N) {
      v_edges[p.y][p.x] = value;
    } else if (dir == S) {
      v_edges[p.y+1][p.x] = value;
    } else if (dir == W) {
      h_edges[p.y][p.x] = value;
    } else if (dir == E) {
      h_edges[p.y][p.x+1] = value;
    }
  }

  public function setPipe(p: Point, mask: Int) {
    set(p, N, (mask & N != 0) ? PIPE : WALL);
    set(p, S, (mask & S != 0) ? PIPE : WALL);
    set(p, W, (mask & W != 0) ? PIPE : WALL);
    set(p, E, (mask & E != 0) ? PIPE : WALL);
  }

  public function get(p: Point, dir: Int): Int {
    if (dir == N) {
      return v_edges[p.y][p.x];
    } else if (dir == S) {
      return v_edges[p.y+1][p.x];
    } else if (dir == W) {
      return h_edges[p.y][p.x];
    } else if (dir == E) {
      return h_edges[p.y][p.x+1];
    }
    return UNKNOWN;
  }
  
  public function count(p: Point, value: Int): Int {
    var count = 0;
    if (get(p, N) == value) count += 1;
    if (get(p, S) == value) count += 1;
    if (get(p, W) == value) count += 1;
    if (get(p, E) == value) count += 1;
    return count;
  }
}  

function readGrid(): GridEdges {
  var stdin = Sys.stdin();
  var lines = new Array<String>();
  try {
    while (true) {
      var line = stdin.readLine();
      lines.push(line);
    }
  } catch (e: Eof) {
  }

  var edges = new GridEdges(lines.length, lines[0].length);
  for (y in 0...lines.length) {
    var line = lines[y];
    for (x in 0...line.length) {
      var c = line.charCodeAt(x);
      var p = new Point(x, y);
      switch c {
        case "|".code: edges.setPipe(p, N | S);
        case "-".code: edges.setPipe(p, W | E);
        case "J".code: edges.setPipe(p, N | W);
        case "L".code: edges.setPipe(p, N | E);
        case "7".code: edges.setPipe(p, S | W);
        case "F".code: edges.setPipe(p, S | E);
        case "#".code: edges.setPipe(p, 0);
        default: // wildcard: leave all 4 edges UNKNOWN
      }
    }
  }

  return edges;
}

function computeCost(edges: GridEdges): Int64 {
  var height = edges.height;
  var width = edges.width;
  var cost: Int64 = 0;
  for (y in 0...height) {
    for (x in 0...width) {
      var p = new Point(x, y);
      var n = edges.get(p, N) == PIPE;
      var s = edges.get(p, S) == PIPE;
      var w = edges.get(p, W) == PIPE;
      var e = edges.get(p, E) == PIPE;

      var n_pipe = (n?1:0) + (s?1:0) + (w?1:0) + (e?1:0);
      if (n_pipe != 2) continue;
      var factor = x*1000 + y + 1;
      if (n && s) cost += 2 * factor;
      if (w && e) cost += 3 * factor;
      if (s && e) cost += 5 * factor;
      if (s && w) cost += 7 * factor;
      if (n && e) cost += 11 * factor;
      if (n && w) cost += 13 * factor;
    }
  }
  return cost;
}


function main() {
  var edges = readGrid();
  var height = edges.height;
  var width = edges.width;

  function process(x: Int, y: Int): Bool {
    var p = new Point(x, y);

    // No other choice.
    if (edges.count(p, WALL) == 2 && edges.count(p, UNKNOWN) > 0) {
      for (dir in [N, S, W, E]) {
        if (edges.get(p, dir) == UNKNOWN) {
          edges.set(p, dir, PIPE);
        }
      }
      return true;
    }
 
    // Fill remaining walls.
    if (edges.count(p, PIPE) == 2 && edges.count(p, UNKNOWN) > 0) {
      for (dir in [N, S, W, E]) {
        if (edges.get(p, dir) == UNKNOWN) {
          edges.set(p, dir, WALL);
        }
      }
      return true;
    }
    return false;
  }

  function do_one() {
    var changed = false;
    for (y in 0...height) {
      for (x in 0...width) {
        if (process(x, y)) {
          changed = true;
        }
      }
    }
    return changed;
  }

  while (true) {
    if (!do_one()) break;
  }

  printGrid(edges);
  printEdgeGrid(edges);
  
  var cost = computeCost(edges);
  Sys.println("Cost: " + cost);

  var dsu = new DSU(height, width);
  for (y in 0...height) {
    for (x in 0...width) {
      var p = new Point(x, y);
      if (edges.get(p, E) == PIPE) {
        dsu.union(p, new Point(x+1, y));
      }
      if (edges.get(p, S) == PIPE) {
        dsu.union(p, new Point(x, y+1));
      }
      if (edges.get(p, W) == PIPE) {
        dsu.union(p, new Point(x-1, y));
      }
      if (edges.get(p, N) == PIPE) {
        dsu.union(p, new Point(x, y-1));
      }
    }
  }

  dumpDSU(dsu, height, width);

  var totalOpenCells = edges.height * edges.width;
  for (y in 0...edges.height) {
    for (x in 0...edges.width) {
      var p = new Point(x, y);
      if (edges.count(p, WALL) == 4) {
        totalOpenCells -= 1;
      }
    }
  }

  function tryPlace(edges: GridEdges, dsu: DSU, x: Int, y: Int): Bool {
    if (y == edges.height) {
      return true;
    }
    var p = new Point(x, y);
    var new_x = (x + 1) % edges.width;
    var new_y = y + (if (new_x == 0) 1 else 0);

    if (edges.count(p, UNKNOWN) == 0) {
      if (edges.count(p, PIPE) != 2 && edges.count(p, WALL) != 4) {
        return false;
      }
      return tryPlace(edges, dsu, new_x, new_y);
    }

    var must_have = 0;
    if (edges.get(p, N) == PIPE) must_have |= N;
    if (edges.get(p, S) == PIPE) must_have |= S;
    if (edges.get(p, W) == PIPE) must_have |= W;
    if (edges.get(p, E) == PIPE) must_have |= E;

    var must_not_have = 0;
    if (edges.get(p, N) == WALL) must_not_have |= N;
    if (edges.get(p, S) == WALL) must_not_have |= S;
    if (edges.get(p, W) == WALL) must_not_have |= W;
    if (edges.get(p, E) == WALL) must_not_have |= E;

    for (parts in [[N, S], [W, E], [N, W], [N, E], [S, W], [S, E]]) {
      var mask = parts[0] | parts[1];
      if ((mask & must_have) != must_have) continue;
      if ((mask & must_not_have) != 0) continue;

      var preN = edges.get(p, N);
      var preS = edges.get(p, S);
      var preW = edges.get(p, W);
      var preE = edges.get(p, E);
      var snapshot = dsu.ops.length;
      var ok = true;

      for (dir in [N, S, W, E]) {
        if ((mask & dir) != 0) {
          if (edges.get(p, dir) == UNKNOWN) {
            var shifted = p.shift(dir);
            if (dsu.connected(p, shifted)) {
              // Only allow closing a loop if it spans all open cells
              if (dsu.size[dsu.find(p)] != totalOpenCells) {
                ok = false;
                break;
              }
            } else {
              dsu.union(p, shifted);
            }
          }
          edges.set(p, dir, PIPE);
        } else {
          edges.set(p, dir, WALL);
        }
      }

      if (ok && tryPlace(edges, dsu, new_x, new_y)) {
        return true;
      }

      edges.set(p, N, preN);
      edges.set(p, S, preS);
      edges.set(p, W, preW);
      edges.set(p, E, preE);
      while (dsu.ops.length > snapshot) {
        dsu.undo();
      }
    }
    return false;
  }
  
  if (tryPlace(edges, dsu, 0, 0)) {
    var cost2 = computeCost(edges);
    Sys.println("Final cost: " + cost2);
  } else {
    Sys.println("No solution found");
  }
}
