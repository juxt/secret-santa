; Step 4: drop the hat. Ivy couldn't promise everyone holds a name, and a
; hat can jam. Instead, everyone sits in a circle of n, and in year y the
; person in seat i buys for the person y seats further round: (i + y) mod n.
; Everyone has a recipient by construction. But now the spec needs numbers.
; Claim: in years 1 to n-1, nobody draws the same colleague twice.
(declare-const n Int)
(declare-const i Int)
(declare-const y1 Int)
(declare-const y2 Int)
(assert (>= n 2))
(assert (and (<= 0 i) (< i n)))
(assert (and (<= 1 y1) (< y1 y2) (<= y2 (- n 1))))

(assert (= (mod (+ i y1) n) (mod (+ i y2) n)))   ; a repeat
(check-sat)   ; unsat: proven for every n
