# Cover letter

Dear Editors,

Please consider the manuscript "What is a round of adaptivity worth? Sharp laws for Gaussian process optimization" for publication in *Mathematics of Operations Research*.

Expensive functions are often evaluated in batches, which saves time but gives up the chance to react to earlier results. The manuscript determines how much can be lost when the function has a Gaussian process prior on a finite domain, with constant mean and known covariance.

- The value per round never increases with the number of rounds, so reducing R rounds to r keeps at least the fraction r/R of the value. This factor cannot be improved.
- For noise-free evaluations, the largest ratio between fully sequential and single-batch values is asymptotically the square root of k/(2 ln k), where k is the number of evaluations. With noise of variance τ², and prior variances at most one, k is replaced by k/(1+τ²).
- With a nonconstant prior mean, or with one unknown hyperparameter, no such bound exists.

Jiang, Chai, González and Garnett (2020) asked for explicit bounds of this kind. The results concern the value of sequential decisions under uncertainty, and I believe they suit the scope of the journal.

I used Claude Code (Anthropic) to suggest the research question and ideas, to develop the results, to draft the proofs and the text, and to write the code and the Lean development. I also used ChatGPT (OpenAI) to review the manuscript. The manuscript states all this. I have reviewed it, including the proofs, and take full responsibility for its content.

The manuscript is not under consideration elsewhere. A preprint and the code are public. The submitted files are anonymized.

Sincerely,

Eduardo Pérez González  
Independent researcher, Zaragoza, Spain  
ORCID: [0009-0007-0303-8839](https://orcid.org/0009-0007-0303-8839)
