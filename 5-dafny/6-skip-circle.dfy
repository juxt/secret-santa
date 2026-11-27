// The last fix: compare the skip with what's left of the circle. Going
// past the end wraps round; otherwise it just doubles. No value ever
// exceeds n, so nothing can overflow, and the size limit disappears. The
// only requirements left are what an office and a calendar mean anyway.

newtype int32 = x: int | -0x8000_0000 <= x < 0x8000_0000

function Pow2(k: nat): nat { if k == 0 then 1 else 2 * Pow2(k - 1) }

// A whole number of n's, at least one, is at least n.
lemma AtLeastOneLot(d: int, n: int)
  requires d >= 1 && n > 0
  ensures d * n >= n
{
  if d > 1 {
    AtLeastOneLot(d - 1, n);
    assert d * n == (d - 1) * n + n;
  }
}

// x = k*n + r with r in [0, n) pins down the remainder.
lemma ModUnique(x: int, n: int, k: int, r: int)
  requires n > 0 && 0 <= r < n && x == k * n + r
  ensures x % n == r
{
  var q, m := x / n, x % n;
  assert (q - k) * n == r - m;
  if q > k { AtLeastOneLot(q - k, n); }
  if q < k { AtLeastOneLot(k - q, n); assert (k - q) * n == m - r; }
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
  requires 2 <= n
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
    if skip >= n - skip {
      ModUnique(2 * skip as int, n as int, 1, 2 * skip as int - n as int);
      skip := skip - (n - skip);    // past the end: wrap round
    } else {
      ModUnique(2 * skip as int, n as int, 0, 2 * skip as int);
      skip := skip + skip;          // still fits
    }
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
