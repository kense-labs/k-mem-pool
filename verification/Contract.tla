---- MODULE Contract ----
\* sync: 48c0f8403037cf5fb86a1f55a576bc359ccb58c8
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@48c0f84
\* anchor accepted: verification/model.k:5@48c0f84
\* anchor post: verification/model.k:5@48c0f84
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {2,3,5,12,13,15,17,18,20,27,28,30,32,33,35,37,38,40}
Observed == {2,3,5,12,13,15,17,18,20,27,28,30,32,33,35,37,38,40}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@48c0f84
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
