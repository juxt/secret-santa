------------------------------- MODULE Santa -------------------------------
(* The draw from the hat, one person at a time, year after year.           *)
(*                                                                          *)
(* TLC explores every state this can reach, for the office named in the     *)
(* .cfg file. It checks the invariants in every state, and by default it    *)
(* also reports a deadlock: a state where nothing can happen next.          *)

EXTENDS FiniteSets

CONSTANT People

VARIABLES
    buys,       \* this year's draw so far: a set of <<giver, receiver>> pairs
    lastYear,   \* last year's draw
    inHat       \* names still in the hat

vars == <<buys, lastYear, inHat>>

HasDrawn(p) == \E q \in People : <<p, q>> \in buys

Init ==
    /\ buys = {}
    /\ lastYear = {}
    /\ inHat = People

\* p takes q's name from the hat. If it's their own name, or the person they
\* bought for last year, they put it back: that draw just can't happen.
Draw(p, q) ==
    /\ ~HasDrawn(p)
    /\ q \in inHat
    /\ q # p
    /\ <<p, q>> \notin lastYear
    /\ buys' = buys \cup {<<p, q>>}
    /\ inHat' = inHat \ {q}
    /\ UNCHANGED lastYear

\* Everyone has drawn: this year becomes last year, names go back in the hat.
NewYear ==
    /\ \A p \in People : HasDrawn(p)
    /\ lastYear' = buys
    /\ buys' = {}
    /\ inHat' = People

Next == (\E p, q \in People : Draw(p, q)) \/ NewYear

Spec == Init /\ [][Next]_vars

\* What the office was promised. The same four promises Ivy proves.
NobodyBuysForThemselves == \A p \in People : <<p, p>> \notin buys
OnePresentEach == \A x, y, z \in People : (<<x, z>> \in buys /\ <<y, z>> \in buys) => x = y
OneNameEach    == \A x, y, z \in People : (<<x, y>> \in buys /\ <<x, z>> \in buys) => y = z
NoRepeats      == buys \cap lastYear = {}

=============================================================================
