---- MODULE Contract ----
\* sync: ad0aedca9ca57d68b755b93073ee28b16bb8dd64
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@ad0aedc
\* anchor accepted: verification/model.k:5@ad0aedc
\* anchor post: verification/model.k:5@ad0aedc
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {3,7}
Observed == {3,7}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@ad0aedc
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
