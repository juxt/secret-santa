; Claim: over years 1 to n-1, everyone buys for every colleague, office of 8.
; If sat: someone never buys for some colleague
; If unsat: verified for 8 people
; For a fixed office of 8 this is a finite question.
(define-const n Int 8)
(declare-const i Int)
(declare-const j Int)
(assert (and (<= 0 i) (< i n) (<= 0 j) (< j n) (distinct i j)))

; A counterexample: i never buys for j in any year.
(assert (forall ((y Int))
  (=> (and (<= 1 y) (<= y (- n 1))) (distinct (mod (+ i y) n) j))))
(check-sat)   ; unsat: verified for 8 people
