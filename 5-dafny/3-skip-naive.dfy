// Step 5, part 2: a new requirement, "keep people guessing". The add-one
// rule is too predictable, so the skip doubles each year: 1, 2, 4, 8, ...
//
// Skip, as a Java or Rust programmer would write it, in 32-bit ints. Dafny
// checks that no arithmetic step can overflow. The loop invariant is the
// hint: what skip holds each time round the loop.

newtype int32 = x: int | -0x8000_0000 <= x < 0x8000_0000

function Pow2(k: nat): nat { if k == 0 then 1 else 2 * Pow2(k - 1) }

lemma Pow2Values()
  ensures Pow2(30) == 0x4000_0000
{
  Pow2Add(10, 10); Pow2Add(10, 20);
  assert Pow2(10) == 1024;
}

lemma Pow2Add(a: nat, b: nat)
  ensures Pow2(a + b) == Pow2(a) * Pow2(b)
{
  if a > 0 { Pow2Add(a - 1, b); }
}

lemma Pow2Grows(a: nat, b: nat)
  requires a <= b
  ensures Pow2(a) <= Pow2(b)
{
  if a < b { Pow2Grows(a, b - 1); }
}

method Skip(year: int32) returns (skip: int32)
  requires 1 <= year
  ensures skip as int == Pow2(year as nat - 1)
{
  skip := 1;
  var y: int32 := 1;
  while y < year
    invariant 1 <= y <= year
    invariant skip as int == Pow2(y as nat - 1)
  {
    if y <= 30 { Pow2Grows(y as nat, 30); Pow2Values(); }   // 2^30 fits
    skip := skip * 2;
    y := y + 1;
  }
}
