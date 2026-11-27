// The doubling rule is fair for an office of 11, but not for 7. Is there
// always a bigger office where it's fair? Dafny can state it. Proving it
// would need a hint, and the hint is Artin's conjecture (1927).

function Pow2(k: nat): nat { if k == 0 then 1 else 2 * Pow2(k - 1) }

function BuysFor(n: nat, year: nat, i: nat): nat
  requires n > 0 && year >= 1
{
  (i + Pow2(year - 1)) % n
}

// Over years 1 to n-1, everyone buys for every colleague exactly once.
ghost predicate Fair(n: nat)
{
  n >= 2 &&
  forall i, j :: 0 <= i < n && 0 <= j < n && i != j ==>
    (exists y :: 1 <= y <= n - 1 && BuysFor(n, y, i) == j) &&
    (forall y1, y2 :: 1 <= y1 <= n - 1 && 1 <= y2 <= n - 1 &&
       BuysFor(n, y1, i) == j && BuysFor(n, y2, i) == j ==> y1 == y2)
}

lemma Scales(size: nat)
  ensures exists n :: n > size && Fair(n)
{
}
