# Cover letter

Dear Editors,

Please consider the manuscript "What is a round of adaptivity worth? Sharp laws for Gaussian process optimization" for publication in *Mathematics of Operations Research*.

Expensive functions are often evaluated in batches, which saves time but gives up the chance to react to earlier results. The manuscript determines how much can be lost when the function has a Gaussian process prior with constant mean and known covariance.

- The value per round never increases with the number of rounds, so reducing R rounds to r keeps at least the fraction r/R of the value. This factor cannot be improved.
- For noise-free evaluations, the largest ratio between fully sequential and single-batch values is asymptotically the square root of k/(2 ln k), where k is the number of evaluations. With noise of variance τ², and prior variances at most one, k is replaced by k/(1+τ²).
- With a non-constant prior mean, or with one unknown hyperparameter, no such bound exists.

Jiang, Chai, González and Garnett (2020) asked for explicit bounds of this kind. The results concern the value of sequential decisions under uncertainty, and we believe they suit the scope of the journal.

An AI assistant (Claude, Anthropic) proposed the problem and the results and wrote the proofs, the code and the draft. This is stated in the acknowledgments. [CONFIRM BEFORE SENDING: I have checked all the proofs and take full responsibility for the content.]

The manuscript is not under consideration elsewhere. [CONFIRM BEFORE SENDING.] A preprint and the code are public. The submitted files are anonymised.

Sincerely,

[NAME, AFFILIATION, ORCID]
