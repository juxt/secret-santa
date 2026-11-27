# Secret Santa, six ways

Code for a Christmas talk about behavioural specification. A workplace Secret Santa is specified
in six tools, one after another. Each step adds one requirement. Each tool meets it, then hits a
wall you can see on screen, and the next tool gets past that wall by changing the language.

The tools aren't better or worse versions of one another. A computer can't settle every question
about every possible run, so each tool is a different bet about what to give up, and about who
does the work when the machine can't.

| Step | Requirement | Tool | Gives up | Who does the work when it gets hard |
| --- | --- | --- | --- | --- |
| 1 | Draw names for our office of 4 | Limboole | "For every": one office at a time | You, writing a formula per office |
| 2 | Write the rules once, for any office | Alloy | Size: every office, up to a bound | Nobody: it bets bugs show up small |
| 3 | Guarantee it for every office | Ivy | What you can say | You, rephrasing until it fits |
| 4 | Drop the hat, use a circle rule | Z3 | A guaranteed answer | The solver searches, and can run out of time |
| 5 | Ship the code | Dafny | Full automation | You, writing the hints |
| 6 | Does it scale for ever? | Lean | Automation altogether | You or an AI, writing the whole argument |

## The three corners

Three things are worth having in a spec language:

- **Expressive**: you can say what you mean ("for every office size", "there's always a bigger one").
- **Automatic**: you press a button and get an answer.
- **Complete**: the answer holds for every case, not just the ones that were checked.

The halting problem means you can't have all three. Limboole and Alloy are automatic, but only
cover the offices they're shown. Ivy is automatic and covers every office, because its language
is restricted. Lean says anything and covers everything, but someone has to find the proof. Z3
tries for all three and pays with a third answer, `unknown`. Dafny sits between Z3 and Lean: Z3
does the checking, and you give it hints whenever it gets stuck.

## Running the demos

Install the tools with `bin/install-tools.sh` (Lean and Z3 are expected on `PATH`), then run each
step's `run.sh`.

### Step 1: Limboole

`1-limboole/`. Propositional logic: true/false variables and nothing else. "Alice buys for Bob"
becomes the variable `Alice_Bob`, and an office of 4 has 16 of them. Limboole always answers.

- A valid draw for 4: Alice ↔ Dave, Bob ↔ Carol.
- With 3 people nobody can swap presents (valid). With 4 they can (Alice ↔ Bob, Carol ↔ Dave).

**Wall:** there's no "for every office size", so every office needs its own formula. With 128
people the formula is 50 MB, and it still says nothing about 129.

### Step 2: Alloy

`2-alloy/`. The rules are written once, in relational logic, and Alloy turns them into the same
kind of formula as step 1 for every office up to a bound. It also has time, so the draw can
change from year to year.

- A draw for 4 people.
- Present-opening chains always come back round: no counterexample in any office up to 6.
- The office is one single chain: counterexample, two swaps among 4.
- No repeats from one year to the next: works for 3, impossible for 2.

**Wall:** "No counterexample found. Assertion may be valid." Alloy says nothing about an office
of 7.

### Step 3: Ivy

`3-ivy/`. The draw from the hat, one person at a time, with no bound on office size or number of
years. Ivy proves every promise: nobody buys for themselves, one present each, one name each, no
repeats from last year.

**Wall:** add the one promise every Secret Santa needs, "if you've drawn, you're holding a
name". That's "for every person there exists a person", and Ivy refuses it:

```
error: The verification condition is not in the fragment FAU.
The following terms may generate an infinite sequence of instantiations:
promise.ivy: line 15: buys(X_h,Y_f)
    (position 1 is a function from person to person)
```

Ivy only accepts questions it can always settle, and following Alice's recipient's recipient for
ever isn't one. Note also what was never stated: that the draw finishes. A hat can jam, with the
last person holding their own name.

### Step 4: Z3

`4-z3/`. Drop the hat. Everyone sits in a circle, and in year y you buy for the person y seats
round. Everyone has a recipient by construction, but the spec now needs arithmetic.

| File | Claim | Z3 | Verdict |
| --- | --- | --- | --- |
| `1-add-one-no-repeats` | Nobody repeats in years 1 to n−1, any office | No counterexample | Proven |
| `2-add-one-covers-office-of-8` | Everyone buys for everyone, office of 8 | No counterexample | Verified |
| `3-add-one-covers-every-office` | Everyone buys for everyone, any office | `timeout` | Unknown |

**Wall:** file 3 is true, and the proof by hand is one line (i buys for j in year (j − i) mod n),
but Z3 can't find it. Integer arithmetic with division by an unknown is past the point where any
solver can promise an answer.

### Step 5: Dafny

`5-dafny/`. Real code, checked for every run. Dafny hands its proof obligations to Z3, so with no
help it fails where Z3 did. The difference is that you can help.

- Everyone buys for everyone, any office: fails with no hint. Add one line, the year in which i
  buys for j, and it's proven.
- New requirement, "keep people guessing": double the skip each year. Dafny flags `skip * 2` in
  32-bit ints as a possible overflow. The Java we'd have shipped has seat 0 buying for seat −2 in
  year 32, and repeating year 1 in year 33. Limit it to 31 years and it verifies.
- The fix doubles the remainder instead of the number, so the skip never exceeds the office
  size. Dafny proves it, and makes us write down an assumption we'd never have stated: at most
  2^30 people.

**Wall:** "there's always a bigger office where doubling is fair" can be stated, but not proven.
The hint it needs is Artin's conjecture, open since 1927.

### Step 6: Lean

`6-lean/`. Imports `../lean-santa`, which must be built first (several hours, about 27 GB). The
same rule and the same definition of fair as in Dafny, with no primes in either.

| Theorem | Says | Verdict |
| --- | --- | --- |
| `not_fair_everywhere` | Not fair for every office (with 4, everyone buys for themselves in year 3) | Impossible |
| `fair_eleven`, `not_fair_seven` | Fair for 11, not for 7, by computation in the kernel | Verified |
| `fair_iff` | Fair exactly when n is prime and 2 is a primitive root | Proven |
| `doubling_scales` | There's always a bigger office where it's fair | Proven |

`#print axioms doubling_scales` lists only Lean's three standard axioms.

**Wall:** no tool is left in the way. What remains is the gaps a machine can't check. The proof
rests on an AI-assisted formalisation of OpenAI's manuscript that nobody has independently
reviewed, and `#print axioms` can't tell you that. And we proved the rule is fair, but never
that it's secret: it's deterministic, so anyone can work out who's buying for them.
