; Claim: with the circle rule, nobody draws the same colleague twice in years 1 to n-1.
; If sat: a repeat
; If unsat: no repeats, in any office
;
; The hat can jam, so the office asks for a rule that can't. Everyone sits in
; a circle of n, and in year y the person in seat i buys for the person y
; seats round: (i + y) mod n. Everyone has a recipient by construction. But
; the rule needs arithmetic, which Ivy doesn't have and Z3 does.
(declare-const n Int)
(declare-const i Int)
(declare-const y1 Int)
(declare-const y2 Int)
(assert (>= n 2))
(assert (and (<= 0 i) (< i n)))
(assert (and (<= 1 y1) (< y1 y2) (<= y2 (- n 1))))

(assert (= (mod (+ i y1) n) (mod (+ i y2) n)))   ; a repeat
(check-sat)   ; unsat: proven for every n
