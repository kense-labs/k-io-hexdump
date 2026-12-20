---- MODULE Contract ----
\* sync: d49ad4d014ae69e71cb770472bcd1b6de17c6dd1
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@d49ad4d
\* anchor accepted: verification/model.k:5@d49ad4d
\* anchor post: verification/model.k:5@d49ad4d
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {13,14,15,16,21,22,23,24,29,30,31,32,37,38,39,40}
Observed == {13,14,15,16,21,22,23,24,29,30,31,32,37,38,39,40}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@d49ad4d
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
