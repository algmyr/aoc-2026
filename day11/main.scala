def build_command(x: String, op: String, y: String, cmp: Option[String], v: Option[String]): Long => Long =
  val operator = op match
    case "+" => (a: Long, b: Long) => a + b
    case "-" => (a: Long, b: Long) => a - b
    case _ => throw new Exception("Invalid operator")

  val comparator = if cmp.isDefined && v.isDefined then
    val v_val = v.map(_.toLong).getOrElse(throw new Exception("Invalid value"))
    cmp.get match
      case "<" => (a: Long) => a < v_val
      case ">" => (a: Long) => a > v_val
      case _ => throw new Exception("Invalid comparator")
    else
      (_: Long) => true

  if x == "acc" then
    val y_val = y.toLong
    (acc: Long) => if comparator(acc) then operator(acc, y_val) else acc
  else if y == "acc" then
    val x_val = x.toLong
    (acc: Long) => if comparator(acc) then operator(x_val, acc) else acc
  else
    throw new Exception("Invalid command")

case class Interval(start: Long, end: Long):
  require(start <= end, "Start must be less than or equal to end")

  def intersect(other: Interval): Interval =
    val s = math.max(this.start, other.start)
    val e = math.min(this.end, other.end)
    if s < e then Interval(s, e) else Interval(0, 0)

  def invert(): Interval =
    // Assume one interval end is infinite.
    val s = this.start
    val e = this.end
    
    this match
      case Interval(s, e) if s == -INF => Interval(e, INF)
      case Interval(s, e) if e == INF => Interval(-INF, s)
      case _ => throw new Exception("Finite intervals not supported")

  def union(other: Interval): Interval =
    val s = math.min(this.start, other.start)
    val e = math.max(this.end, other.end)
    Interval(s, e)

val INF = 10000000000000000L

def build_reverse_interval_command(x: String, op: String, y: String, cmp: Option[String], v: Option[String]): List[Interval] => List[Interval] =
  val rev_interval_operator = if x == "acc" then
    // new_acc <- acc op y
    val y_val = y.toLong
    op match
      case "+" => (i: Interval) => Interval(i.start - y_val, i.end - y_val)
      case "-" => (i: Interval) => Interval(i.start + y_val, i.end + y_val)
      case _ => throw new Exception("Invalid operator")
  else if y == "acc" then
    // new_acc <- x op acc
    val x_val = x.toLong
    op match
      case "+" => (i: Interval) => Interval(i.start - x_val, i.end - x_val)
      // x - [i.start, i.end)
      // (x - i.start, x - i.end]
      // [x - i.start + 1, x - i.end + 1)
      case "-" => (i: Interval) => Interval(x_val - i.end + 1, x_val - i.start + 1)
      case _ => throw new Exception("Invalid operator")
  else
    throw new Exception("Invalid command")

  val comparator = if cmp.isDefined && v.isDefined then
    val v_val = v.map(_.toLong).getOrElse(throw new Exception("Invalid value"))
    cmp.get match
        case "<" => () => Interval(-INF, v_val)
        case ">" => () => Interval(v_val+1, INF)
        case _ => throw new Exception("Invalid comparator")
    else
      () => Interval(-INF, INF)

    (accs: List[Interval]) => accs.flatMap(i => {
      var vals = List[Interval]()
      vals = rev_interval_operator(i).intersect(comparator()) :: vals
      vals = i.intersect(comparator().invert()) :: vals
      vals
    })

@main def aoc() =
  val lines = Iterator.continually(io.StdIn.readLine()).takeWhile(_ != null).toList
  val res1 = lines.map { line =>
    line.split(" ").toList match
      case "acc" :: "=" :: x :: op :: y :: Nil =>
        build_command(x, op, y, None, None)
      case "acc" :: "=" :: x :: op :: y :: "if" :: "acc" :: cmp :: v :: Nil =>
        build_command(x, op, y, Some(cmp), Some(v))
      case _ =>
        throw new Exception(s"Invalid command: $line")
  }.foldLeft(2026L)((acc, cmd) => cmd(acc))

  def merge_intervals(intervals: List[Interval]): List[Interval] =
    val nonEmpty = intervals.filter(i => i.start < i.end)
    if nonEmpty.isEmpty then return Nil

    val sorted = nonEmpty.sortBy(_.start)
    var merged = List(sorted.head)

    sorted.tail.foreach { i =>
      val prev = merged.head
      if i.start <= prev.end then
        merged = i.union(prev) :: merged.tail
      else
        merged = i :: merged
    }
    merged

  val reverse_interval_commands = lines.map {
    line =>
      line.split(" ").toList match
        case "acc" :: "=" :: x :: op :: y :: Nil =>
          build_reverse_interval_command(x, op, y, None, None)
        case "acc" :: "=" :: x :: op :: y :: "if" :: "acc" :: cmp :: v :: Nil =>
          build_reverse_interval_command(x, op, y, Some(cmp), Some(v))
        case _ =>
          throw new Exception(s"Invalid command: $line")
  }
  val res2 = reverse_interval_commands.reverse.foldLeft(List[Interval](Interval(2026L, 2027L))) {
    (acc, cmd) => merge_intervals(cmd(acc))
  }.map(i => i.end - i.start).sum

  println(s"Part 1: ${res1}")
  println(s"Part 2: ${res2}")

