// Not part of the talk's thread (step 2 is TLA+). Write the rules once,
// for an office of any size.
//
// Alloy turns this into the same kind of formula Limboole solved, for every
// office up to a bound, and checks them all. One spec instead of one formula
// per office. The price: it only ever looks at offices up to the bound.

sig Person {
  var buysFor: one Person     // var: the draw changes from year to year
}

// Every year's draw is valid: nobody buys for themselves, and everyone
// receives exactly one present.
fact validDraw {
  always all p: Person {
    p.buysFor != p
    one buysFor.p
  }
}

// Next year, nobody draws the person they had this year.
pred noRepeats {
  always all p: Person | p.buysFor' != p.buysFor
}

// 1. Show me a draw for four people.
run aDraw {} for exactly 4 Person

// 2. At the party, presents are opened in a chain: you open yours, then the
//    person you bought for opens theirs. Do the chains always come back round?
assert chainsComeBack {
  always all p: Person | p in p.^buysFor
}
check chainsComeBack for 6

// 3. Is it all one chain, so the whole office gets to watch every present?
assert oneChain {
  always all p, q: Person | q in p.^buysFor
}
check oneChain for 6

// 4. Can we run the no-repeats rule year after year?
run yearAfterYear { noRepeats } for exactly 3 Person
run yearAfterYearForTwo { noRepeats } for exactly 2 Person
