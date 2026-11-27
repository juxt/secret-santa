---------------------------- MODULE SantaRetry ----------------------------
(* The fix for the jam: if nobody can draw, put this year's names back in   *)
(* the hat and start the year's draw again.                                 *)
(*                                                                          *)
(* That removes the deadlock. But does every year's draw now finish? That's *)
(* a liveness property: "eventually, something good happens". TLC checks it *)
(* too, given an assumption about fairness: that a draw which keeps being   *)
(* possible eventually happens.                                             *)

EXTENDS Santa

Jammed ==
    /\ ~\A p \in People : HasDrawn(p)
    /\ ~\E p, q \in People : ENABLED Draw(p, q)

Restart ==
    /\ Jammed
    /\ buys' = {}
    /\ inHat' = People
    /\ UNCHANGED lastYear

NextRetry == Next \/ Restart

FairSpec ==
    /\ Init /\ [][NextRetry]_vars
    /\ \A p, q \in People : SF_vars(Draw(p, q))
    /\ WF_vars(NewYear)
    /\ WF_vars(Restart)

\* Every year's draw finishes, again and again, for ever.
DrawAlwaysFinishes == []<>(\A p \in People : HasDrawn(p))

=============================================================================
