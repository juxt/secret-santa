// The fix: keep the skip as a remainder, doubling it mod n each year, so
// the number never grows past the office size. Dafny proves it can't
// overflow and that it agrees with 2^(year-1) mod n, for every year.
// It also makes us write down an assumption we'd never have stated: the
// office has at most 2^30 people, or doubling the remainder overflows.

newtype int32 = x: int | -0x8000_0000 <= x < 0x8000_0000

function Pow2(k: nat): nat { if k == 0 then 1 else 2 * Pow2(k - 1) }

// x = k*n + r with r in [0, n) pins down the remainder. Dafny's own
// arithmetic library proves this; the solver can't find it unaided.
lemma ModUnique(x: int, n: int, k: int, r: int)
  requires n > 0 && 0 <= r < n && x == k * n + r
  ensures x % n == r
{
  Std.Arithmetic.DivMod.LemmaFundamentalDivModConverse(x, n, k, r);
}

// Doubling the remainder gives the remainder of the double.
lemma DoubleMod(a: nat, n: nat)
  requires n > 0
  ensures (2 * (a % n)) % n == (2 * a) % n
{
  var q, r := a / n, a % n;
  if 2 * r < n {
    ModUnique(2 * r, n, 0, 2 * r);
    ModUnique(2 * a, n, 2 * q, 2 * r);
  } else {
    ModUnique(2 * r, n, 1, 2 * r - n);
    ModUnique(2 * a, n, 2 * q + 1, 2 * r - n);
  }
}

method Skip(n: int32, year: int32) returns (skip: int32)
  requires 2 <= n <= 0x4000_0000
  requires 1 <= year
  ensures 0 <= skip < n
  ensures skip as int == Pow2(year as nat - 1) % n as int
{
  skip := 1;
  var y: int32 := 1;
  while y < year
    invariant 1 <= y <= year
    invariant 0 <= skip < n
    invariant skip as int == Pow2(y as nat - 1) % n as int
  {
    DoubleMod(Pow2(y as nat - 1), n as nat);
    skip := (skip * 2) % n;
    y := y + 1;
  }
}

method Main() {
  var y: int32 := 30;
  while y <= 33 {
    var s := Skip(11, y);
    print "year ", y, ": skip = ", s, ", seat 0 buys for seat ", s, "\n";
    y := y + 1;
  }
}
