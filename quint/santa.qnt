// The draw from the hat, one person at a time, year after year.
// The same model as ../2-tla/Santa.tla, in Quint's syntax. Not part of the talk.
module santa {
  const PEOPLE: Set[str]

  var buys: Set[(str, str)]       // this year's draw so far: (giver, receiver)
  var lastYear: Set[(str, str)]   // last year's draw
  var inHat: Set[str]             // names still in the hat

  def hasDrawn(p: str): bool = buys.exists(((g, _)) => g == p)
  def everyoneHasDrawn: bool = PEOPLE.forall(p => hasDrawn(p))

  action init = all {
    buys' = Set(),
    lastYear' = Set(),
    inHat' = PEOPLE,
  }

  // p takes q's name from the hat. Their own name, or last year's person,
  // goes straight back: that draw just can't happen.
  action draw(p: str, q: str): bool = all {
    not(hasDrawn(p)),
    inHat.contains(q),
    q != p,
    not(lastYear.contains((p, q))),
    buys' = buys.union(Set((p, q))),
    inHat' = inHat.exclude(Set(q)),
    lastYear' = lastYear,
  }

  // Everyone has drawn: this year becomes last year, names go back.
  action newYear = all {
    everyoneHasDrawn,
    lastYear' = buys,
    buys' = Set(),
    inHat' = PEOPLE,
  }

  action step = any {
    nondet p = PEOPLE.oneOf()
    nondet q = PEOPLE.oneOf()
    draw(p, q),
    newYear,
  }

  // What the office was promised.
  val nobodyBuysForThemselves = PEOPLE.forall(p => not(buys.contains((p, p))))
  val onePresentEach = tuples(PEOPLE, PEOPLE, PEOPLE).forall(((x, y, z)) =>
    (buys.contains((x, z)) and buys.contains((y, z))) implies x == y)
  val oneNameEach = tuples(PEOPLE, PEOPLE, PEOPLE).forall(((x, y, z)) =>
    (buys.contains((x, y)) and buys.contains((x, z))) implies y == z)
  val noRepeats = buys.intersect(lastYear) == Set()
  val promises = nobodyBuysForThemselves and onePresentEach and oneNameEach and noRepeats

  // A question Quint can ask with a test-like run: is a jam reachable?
  // Stated as an invariant that says "never jammed", so a violation is a jam.
  val jammed = not(everyoneHasDrawn) and
    tuples(PEOPLE, PEOPLE).forall(((p, q)) =>
      hasDrawn(p) or not(inHat.contains(q)) or p == q or lastYear.contains((p, q)))
  val neverJammed = not(jammed)
}

module office3 {
  import santa(PEOPLE = Set("Alice", "Bob", "Carol")).*
}
