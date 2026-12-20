---- MODULE Contract ----
\* sync: ccbe00d7e490eb77d3f818ff1ece93864388e7ea
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ccbe00d
\* anchor accepted: verification/model.k:5@ccbe00d
\* anchor post: verification/model.k:5@ccbe00d
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,7}
Observed == {3,7}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ccbe00d
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
