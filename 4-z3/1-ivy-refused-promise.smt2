; Step 4: the same hat draw as steps 2 and 3, any number of people.
; Claim: if you've drawn, you're holding a name. The promise Ivy refused.
; If sat: someone has drawn but holds no name
; If unsat: the promise holds, for every office
;
; Ivy runs on Z3. It refused to ask this because "for every person there's
; a person" is a question Z3 isn't guaranteed to settle. Ask Z3 directly.
; Checked the way Ivy checks: assume it before someone draws, show it after.
(declare-sort Person 0)
(declare-fun buys (Person Person) Bool)      ; this year's draw so far
(declare-fun drawn (Person) Bool)            ; has taken a name from the hat
(declare-fun inHat (Person) Bool)            ; name still in the hat
(declare-fun lastYear (Person Person) Bool)  ; last year's draw

; Before: the promise holds.
(assert (forall ((x Person)) (=> (drawn x) (exists ((y Person)) (buys x y)))))

; p draws q from the hat.
(declare-const p Person)
(declare-const q Person)
(assert (and (not (drawn p)) (inHat q) (distinct p q) (not (lastYear p q))))
(define-fun buys2 ((x Person) (y Person)) Bool (or (buys x y) (and (= x p) (= y q))))
(define-fun drawn2 ((x Person)) Bool (or (drawn x) (= x p)))

; After: anyone who has drawn but holds no name?
(assert (not (forall ((x Person)) (=> (drawn2 x) (exists ((y Person)) (buys2 x y))))))
(check-sat)
