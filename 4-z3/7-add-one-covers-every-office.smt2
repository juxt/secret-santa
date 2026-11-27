; Claim: over years 1 to n-1, everyone buys for every colleague, any office.
; If sat: someone never buys for some colleague
; If unsat: true for every office
; The same claim for every office size. It is true, and the proof by hand is
; one line. But "for every year" inside "for every office size", with
; division by an unknown, puts it beyond what Z3 can promise to settle.
(declare-const n Int)
(declare-const i Int)
(declare-const j Int)
(assert (>= n 2))
(assert (and (<= 0 i) (< i n) (<= 0 j) (< j n) (distinct i j)))

(assert (forall ((y Int))
  (=> (and (<= 1 y) (<= y (- n 1))) (distinct (mod (+ i y) n) j))))
(check-sat)   ; timeout
