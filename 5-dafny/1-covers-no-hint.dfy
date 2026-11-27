// Step 5: the claim Z3 timed out on, now in Dafny. Dafny hands its proof
// obligations to Z3, so with no help it fails in the same place.

// The add-one rule: in year y, seat i buys for the person y seats round.
function BuysFor(n: nat, year: nat, i: nat): nat
  requires n > 0
{
  (i + year) % n
}

// Over years 1 to n-1, everyone buys for every colleague.
lemma EveryoneBuysForEveryone(n: nat, i: nat, j: nat)
  requires n >= 2 && i < n && j < n && i != j
  ensures exists year :: 1 <= year <= n - 1 && BuysFor(n, year, i) == j
{
}
