// Ordinary Java calling the Skip that Dafny verified and compiled.
// The Dafny contract says what n may be. Java has never heard of it.
public class Caller {
  public static void main(String[] args) {
    int n = 2_000_000_000;   // a big office
    for (int year = 31; year <= 33; year++) {
      long right = java.math.BigInteger.TWO.pow(year - 1)
          .mod(java.math.BigInteger.valueOf(n)).longValue();
      int skip = _System.__default.Skip(n, year);
      System.out.println("year " + year + ": skip = " + skip
          + (skip == right ? "" : "   should be " + right));
    }
  }
}
