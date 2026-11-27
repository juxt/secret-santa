; Claim: can the draw jam, with exactly three people?
; If sat: a jam exists
; If unsat: the draw can never jam
;
; Bound the office and the question is easy again.
(declare-sort Person 0)
(declare-fun buys (Person Person) Bool)      ; this year's draw so far
(declare-fun drawn (Person) Bool)            ; has taken a name from the hat
(declare-fun inHat (Person) Bool)            ; name still in the hat
(declare-fun lastYear (Person Person) Bool)  ; last year's draw

; What holds at every step: the seven facts Ivy proved, file 1's promise,
; and its twin for the hat (a name out of the hat is held by someone),
; which Z3 proves the same way.
(assert (forall ((x Person)) (not (buys x x))))
(assert (forall ((x Person) (y Person) (z Person)) (=> (and (buys x z) (buys y z)) (= x y))))
(assert (forall ((x Person) (y Person) (z Person)) (=> (and (buys x y) (buys x z)) (= y z))))
(assert (forall ((x Person) (y Person)) (not (and (buys x y) (lastYear x y)))))
(assert (forall ((x Person) (y Person)) (=> (buys x y) (drawn x))))
(assert (forall ((x Person) (y Person)) (=> (buys x y) (not (inHat y)))))
(assert (forall ((x Person)) (=> (drawn x) (exists ((y Person)) (buys x y)))))
(assert (forall ((y Person)) (=> (not (inHat y)) (exists ((x Person)) (buys x y)))))
(assert (forall ((x Person)) (not (lastYear x x))))
(assert (forall ((x Person) (y Person) (z Person)) (=> (and (lastYear x z) (lastYear y z)) (= x y))))

; Exactly three people: a bounded question, TLC's territory.
(declare-const a Person)
(declare-const b Person)
(declare-const c Person)
(assert (distinct a b c))
(assert (forall ((x Person)) (or (= x a) (= x b) (= x c))))

; A jam: someone hasn't drawn, and nobody who hasn't drawn can take any
; name left in the hat.
(assert (exists ((x Person)) (not (drawn x))))
(assert (forall ((p Person) (q Person))
  (=> (and (not (drawn p)) (inHat q)) (or (= p q) (lastYear p q)))))
(check-sat)
(get-model)
