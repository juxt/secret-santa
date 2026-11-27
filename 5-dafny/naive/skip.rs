// The same skip in Rust, with no verifier. Try it in debug and release.
fn main() {
    let n: i32 = 11;
    for year in 30..=33 {
        let skip: i32 = 1 << (year - 1);
        println!("year {year}: skip = {skip}, seat 0 buys for seat {}", skip % n);
    }
}
