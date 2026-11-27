import SecretSanta

/-!
# Step 6: does it scale for ever?

Dafny could state "there's always a bigger office where doubling is fair", but not prove it:
the hint it needed was a 99-year-old conjecture. In Lean there's no limit on what you can say
or prove. The price is that someone has to write the whole argument. Here, people and AI wrote
it, in `../lean-santa`, on top of an AI-assisted formalisation of OpenAI's October 2026 proof
of Artin's conjecture.

The rule and the requirement, exactly as in Dafny: in year `y`, seat `i` buys for seat
`i + 2^(y-1)`, and the office is fair if everyone buys for every colleague exactly once in
`n - 1` years. No primes anywhere.
-/

open SecretSanta

#print buysFor
#print Fair

-- Impossible: it isn't fair for every office. With 4 people, in year 3, everyone buys for
-- themselves.
#check (not_fair_everywhere : ¬ ∀ n, 3 ≤ n → Fair n)
#check (office_of_four_year_three : ∀ i : ZMod 4, buysFor 4 3 i = i)

-- Verified: fair for 11, not for 7, checked by computation inside Lean's kernel.
#check (fair_eleven : Fair 11)
#check (not_fair_seven : ¬ Fair 7)

-- Proven: the primes come out of the requirement. Fair exactly when the office size is a prime
-- and doubling 1 visits every seat (2 is a "primitive root").
#check (fair_iff : ∀ n, 3 ≤ n → (Fair n ↔ n.Prime ∧ orderOf (2 : ZMod n) = n - 1))

-- Proven: however big the company grows, there's a bigger office where the rule is fair.
#check (doubling_scales : ∀ N : ℕ, ∃ n, N < n ∧ Fair n)

-- What it rests on.
#print axioms doubling_scales
