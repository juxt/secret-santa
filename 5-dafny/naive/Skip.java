// A new requirement: "keep people guessing". The add-one rule is too
// predictable, so the skip doubles each year: 1, 2, 4, 8, ...
// This is the code you would write.
public class Skip {
  public static void main(String[] args) {
    int n = 11;
    for (int year = 30; year <= 33; year++) {
      int skip = 1 << (year - 1);
      System.out.println("year " + year + ": skip = " + skip
          + ", seat 0 buys for seat " + (0 + skip) % n);
    }
  }
}
