// The same lemma, with the one line a person would write on a whiteboard:
// which year i buys for j. Z3 checks the rest.

function BuysFor(n: nat, year: nat, i: nat): nat
  requires n > 0
{
  (i + year) % n
}

lemma EveryoneBuysForEveryone(n: nat, i: nat, j: nat)
  requires n >= 2 && i < n && j < n && i != j
  ensures exists year :: 1 <= year <= n - 1 && BuysFor(n, year, i) == j
{
  var year := if j > i then j - i else j + n - i;   // the hint
  assert BuysFor(n, year, i) == j;
}
