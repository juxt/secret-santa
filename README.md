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
| 2 | Run the draw, step by step | TLA+ | Size: every state, small offices only | Nobody: it bets bugs show up small |
| 3 | Guarantee it for every office | Ivy | What you can say | You, rephrasing until it fits |
| 4 | Say what Ivy wouldn't; a rule that can't jam | Z3 | A guaranteed answer | The solver searches, and can run out of time |
| 5 | Ship the code | Dafny | Full automation | You, writing the hints |
| 6 | Does it scale for ever? | Lean | Automation altogether | You or an AI, writing the whole argument |

## The three corners

Three things are worth having in a spec language:

- **Expressive**: you can say what you mean ("for every office size", "there's always a bigger one").
- **Automatic**: you press a button and get an answer.
- **Complete**: the answer holds for every case, not just the ones that were checked.

The halting problem means you can't have all three. Limboole and TLA+ are automatic, but only
cover the offices they're shown. Ivy is automatic and covers every office, because its language
is restricted. Lean says anything and covers everything, but someone has to find the proof. Z3
tries for all three and pays with a third answer, `unknown`. Dafny sits between Z3 and Lean: Z3
does the checking, and you give it hints whenever it gets stuck.

## Running the demos

Install the tools with `bin/install-tools.sh` (Lean, Z3, Java and Rust are expected on `PATH`),
then run each step's `run.sh`.

### Step 1: Limboole

`1-limboole/`. Propositional logic: true/false variables and nothing else. "Alice buys for Bob"
becomes the variable `Alice_Bob`, and an office of 4 has 16 of them. Limboole always answers.

- A valid draw for 4: Alice ↔ Dave, Bob ↔ Carol.
- With 3 people nobody can swap presents (valid). With 4 they can (Alice ↔ Bob, Carol ↔ Dave).

**Wall:** there's no "for every office size", so every office needs its own formula. With 128
people the formula is 50 MB, and it still says nothing about 129.

### Step 2: TLA+

`2-tla/`. The draw as a process: one person at a time takes a name from the hat, and anyone who
gets their own name, or last year's, puts it back. TLC explores every state a small office can
reach and checks the same four promises Ivy proves in step 3.

- **The jam, found unasked.** TLC checks for deadlock by default: Bob draws Alice, Alice draws
  Bob, and Carol is left holding her own name.
- **The fix: if it jams, start that year's draw again.** No more deadlock. But "every draw
  eventually finishes" fails: TLC finds a run that jams three different ways in turn and
  restarts for ever. A random draw finishes almost surely, but that's a statement about
  probability, and TLA+ can only say "always" and "eventually". Every single draw does happen
  in the loop, so the fairness assumption can't rule it out either.
- **Two people:** year 2 can never happen. The only names left are last year's.

**Wall:** everything TLC says is about offices of 2 or 3. It says nothing about 4, let alone 400.

### Step 3: Ivy

`3-ivy/`. The same draw as step 2, with no bound on office size or number of years. Ivy proves every promise: nobody buys for themselves, one present each, one name each, no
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
ever isn't one. And Ivy can't even state what TLC found in step 2: that the draw finishes.

### Step 4: Z3

`4-z3/`. Z3 is the engine underneath Ivy, used directly. It lets you say what Ivy won't
(for every person there's a person, arithmetic) and tries to answer anyway. It starts on the
same hat draw as steps 2 and 3, for any number of people.

| File | Question | Z3 | What it shows |
| --- | --- | --- | --- |
| `1-ivy-refused-promise` | If you've drawn, you hold a name | Proven, instantly | Ivy's ceiling, fixed: Ivy refused only because Z3 might not answer |
| `2-can-it-jam` | Can the draw jam? | Yes, office of 1 | Z3 picks the office size itself. A person alone can only draw their own name |
| `3-can-it-jam-three-or-more` | Can it jam, with at least 3? | `timeout` | The cost: TLC answered this in under a second |
| `4-can-it-jam-exactly-three` | Can it jam, with exactly 3? | Yes, instantly | Bound it and it's easy again |
| `5-add-one-no-repeats` | Circle rule: nobody repeats | Proven | The hat can jam, so use a rule that can't. It needs arithmetic, which Ivy lacks |
| `6-add-one-covers-office-of-8` | Everyone buys for everyone, office of 8 | Verified | |
| `7-add-one-covers-every-office` | Everyone buys for everyone, any office | `timeout` | True, with a one-line proof Z3 can't find |

Z3 gains on what you can say and loses on automation. Ivy's refused sentence is proven, but a
question TLC settled in a second now has no answer.

**Wall:** file 7 is true, and the proof by hand is one line (i buys for j in year (j − i) mod n),
but Z3 can't find it.

### Step 5: Dafny

`5-dafny/`. Real code, checked for every run. Dafny hands its proof obligations to Z3, so with no
help it fails where Z3 did. The difference is that you can help.

Everyone buys for everyone, any office: fails with no hint. Add one line, the year in which i
buys for j, and it's proven.

Then a new requirement, "keep people guessing": double the skip each year. The rest of the step
follows one function, `Skip`, from naive to verified. Each version is one small edit, and each
`requires` line is an assumption made visible.

| File | Change | Dafny | What it means |
| --- | --- | --- | --- |
| `3-skip-naive` | Double a 32-bit int | Possible overflow | Shipped (`naive/`), year 32 has seat 0 buying for seat −2. Year 33: Java repeats year 1, Rust panics in debug and repeats year 1 in release |
| `4-skip-31-years` | `requires year <= 31` | Verified | The overflow is still there, now written into the contract |
| `5-skip-remainder` | Double the remainder | Verified, `requires n <= 2^30` | Every year works, but a new limit appears that nobody would have thought to state |
| `boundary/Caller.java` | Call it from Java with 2 billion people | Not checked | The verified code returns wrong answers without any error. Java never saw the contract |
| `6-skip-circle` | Compare with what's left of the circle | Verified, only `n >= 2` | Nothing can overflow. The same Java caller gets the right answers |

`translate.sh` compiles a verified `Skip` to Java and Rust, builds both and runs them, leaving the
generated sources in `5-dafny/build/`. The proof covers the Dafny program. The translation is
trusted, not proven: the generated Rust even contains an `unsafe` block whose only justification
is a `SAFETY:` comment.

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

## Also in the repo, outside the talk

- `alloy/`: the draws as finished results rather than a process. Alloy compiles to the same
  kind of SAT problem as Limboole, and can ask "can this happen?" directly: no repeats from year
  to year is impossible for 2 people.
- `quint/`: the TLA+ model in Quint's syntax, closer to TypeScript. It finds the jam only if you
  ask: its random simulator can't tell a jam from an unlucky pick, and it runs TLC with
  `-deadlock`, which turns TLC's jam check off.
