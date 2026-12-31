import Mathlib

/-!
# Sequential separation (Lemma 3 of the paper)

`ξ 0, …, ξ (n-1)` are independent with a centred law `ν`, and `X j = ∑ i < j, c j i ξ i + ε j ξ j`. The
player stops at the first `j` with `ξ j > T`. With `q = ν(T, ∞)` and `a = ∫_{x > T} x dν`,
`E X_I ≥ ε T (1 - (1-q)^n) - D a / √(q (1-q))`. For the normal law `a` is the density at `T`.
-/

open MeasureTheory Finset

namespace RoundLaw

variable {ν : Measure ℝ} [IsProbabilityMeasure ν] {n : ℕ}

/-- The factor of coordinate `i` in the event "the first innovation above `T` is `j`". -/
noncomputable def hit (T : ℝ) (j i : Fin n) (x : ℝ) : ℝ :=
  if i < j then (if x ≤ T then 1 else 0) else if i = j then (if T < x then 1 else 0) else 1

/-- Indicator of the event "the first innovation above `T` is `j`". -/
noncomputable def first (T : ℝ) (j : Fin n) (x : Fin n → ℝ) : ℝ := ∏ i, hit T j i (x i)

lemma first_eq (T : ℝ) (j : Fin n) (x : Fin n → ℝ) :
    first T j x = if (∀ i < j, x i ≤ T) ∧ T < x j then 1 else 0 := by
  unfold first
  split_ifs with h
  · refine prod_eq_one fun i _ => ?_
    unfold hit
    by_cases h1 : i < j
    · simp [h1, h.1 i h1]
    · by_cases h2 : i = j
      · subst h2; simp [h.2]
      · simp [h1, h2]
  · by_cases h2 : T < x j
    · have : ∃ i < j, ¬ x i ≤ T := by
        by_contra hc; push_neg at hc; exact h ⟨hc, h2⟩
      obtain ⟨i, hi, hx⟩ := this
      exact prod_eq_zero (mem_univ i) (by simp [hit, hi, hx])
    · exact prod_eq_zero (mem_univ j) (by simp [hit, h2])

/-- `E[ξ l; I = j]` as a product. -/
lemma mul_first (T : ℝ) (j l : Fin n) (x : Fin n → ℝ) :
    x l * first T j x = ∏ i, (if i = l then x i * hit T j i (x i) else hit T j i (x i)) := by
  unfold first
  rw [← mul_prod_erase univ _ (mem_univ l), ← mul_prod_erase univ (fun i => if i = l then _ else _) (mem_univ l)]
  rw [if_pos rfl, mul_assoc]
  congr 1; congr 1
  exact prod_congr rfl fun i hi => by rw [if_neg (ne_of_mem_erase hi)]

variable (ν) in
/-- `P(ξ > T)`. -/
noncomputable def tail (T : ℝ) : ℝ := ∫ x, (if T < x then (1 : ℝ) else 0) ∂ν

variable (ν) in
/-- `E[ξ; ξ > T]`. -/
noncomputable def upper (T : ℝ) : ℝ := ∫ x, x * (if T < x then (1 : ℝ) else 0) ∂ν

lemma int_ind (T : ℝ) : Integrable (fun x : ℝ => if T < x then (1 : ℝ) else 0) ν := by
  have : (fun x : ℝ => if T < x then (1 : ℝ) else 0) = (Set.Ioi T).indicator fun _ => 1 := by
    funext x; simp [Set.indicator]
  rw [this]; exact (integrable_const 1).indicator measurableSet_Ioi

omit [IsProbabilityMeasure ν] in
lemma int_mul_ind (h : Integrable (fun x : ℝ => x) ν) (T : ℝ) :
    Integrable (fun x : ℝ => x * if T < x then (1 : ℝ) else 0) ν := by
  have : (fun x : ℝ => x * if T < x then (1 : ℝ) else 0) = (Set.Ioi T).indicator fun x => x := by
    funext x; simp [Set.indicator]
  rw [this]; exact h.indicator measurableSet_Ioi

lemma compl_ind (T x : ℝ) : (if x ≤ T then (1 : ℝ) else 0) = 1 - if T < x then 1 else 0 := by
  by_cases h : T < x
  · simp [h, not_le.mpr h]
  · simp [h, not_lt.mp h]

lemma int_low (T : ℝ) : ∫ x, (if x ≤ T then (1 : ℝ) else 0) ∂ν = 1 - tail ν T := by
  simp only [compl_ind]
  rw [integral_sub (integrable_const _) (int_ind T)]; simp [tail]

omit [IsProbabilityMeasure ν] in
lemma int_mul_low (h : Integrable (fun x : ℝ => x) ν) (h0 : ∫ x, x ∂ν = 0) (T : ℝ) :
    ∫ x, x * (if x ≤ T then (1 : ℝ) else 0) ∂ν = - upper ν T := by
  simp only [compl_ind, mul_sub, mul_one]
  rw [integral_sub h (int_mul_ind h T), h0]; simp [upper]

lemma card_lt (j : Fin n) : (univ.filter fun i : Fin n => i < j).card = j := by
  have : (univ.filter fun i : Fin n => i < j) = Iio j := by ext; simp
  rw [this, Fin.card_Iio]

/-- `E[ξ j; I = j] = a (1-q)^j`. -/
lemma integral_self (T : ℝ) (j : Fin n) :
    ∫ x, x j * first T j x ∂(Measure.pi fun _ : Fin n => ν) = upper ν T * (1 - tail ν T) ^ (j : ℕ) := by
  simp only [mul_first]
  rw [integral_fintype_prod_eq_prod (Fin n) (fun i y => if i = j then y * hit T j i y else hit T j i y)]
  have : ∀ i : Fin n, ∫ y, (if i = j then y * hit T j i y else hit T j i y) ∂ν
      = (if i = j then upper ν T else 1) * (if i < j then 1 - tail ν T else 1) := by
    intro i
    by_cases h2 : i = j
    · subst h2; simp [hit, upper]
    · by_cases h1 : i < j
      · simp [hit, h1, h2, int_low]
      · simp [hit, h1, h2]
  simp only [this]
  rw [prod_mul_distrib, prod_ite_eq' univ j, if_pos (mem_univ j), prod_ite, prod_const, prod_const_one,
    mul_one, card_lt]

/-- `E[ξ l; I = j] = - a q (1-q)^(j-1)` for `l < j`. -/
lemma integral_past (h : Integrable (fun x : ℝ => x) ν) (h0 : ∫ x, x ∂ν = 0) (T : ℝ) {l j : Fin n}
    (hl : l < j) :
    ∫ x, x l * first T j x ∂(Measure.pi fun _ : Fin n => ν)
      = - upper ν T * tail ν T * (1 - tail ν T) ^ ((j : ℕ) - 1) := by
  simp only [mul_first]
  rw [integral_fintype_prod_eq_prod (Fin n) (fun i y => if i = l then y * hit T j i y else hit T j i y)]
  have : ∀ i : Fin n, ∫ y, (if i = l then y * hit T j i y else hit T j i y) ∂ν
      = (if i = l then - upper ν T else 1) * (if i = j then tail ν T else 1)
        * (if i < j ∧ i ≠ l then 1 - tail ν T else 1) := by
    intro i
    by_cases h2 : i = l
    · subst h2
      have := int_mul_low h h0 T
      simp only [mul_ite, mul_one, mul_zero] at this
      simp [hit, hl, hl.ne, this]
    · by_cases h3 : i = j
      · subst h3; simp [hit, h2, tail]
      · by_cases h1 : i < j
        · simp [hit, h1, h2, h3, int_low]
        · simp [hit, h1, h2, h3]
  simp only [this]
  rw [prod_mul_distrib, prod_mul_distrib, prod_ite_eq' univ l, if_pos (mem_univ l), prod_ite_eq' univ j,
    if_pos (mem_univ j), prod_ite, prod_const, prod_const_one, mul_one]
  congr 2
  have : (univ.filter fun i : Fin n => i < j ∧ i ≠ l) = (univ.filter fun i : Fin n => i < j).erase l := by
    ext i; simp [and_comm]
  rw [this, card_erase_of_mem (by simp [hl]), card_lt]

lemma integrable_mul_first (h : Integrable (fun x : ℝ => x) ν) (T : ℝ) (j l : Fin n) :
    Integrable (fun x : Fin n → ℝ => x l * first T j x) (Measure.pi fun _ : Fin n => ν) := by
  simp only [mul_first]
  refine Integrable.fintype_prod (f := fun i y => if i = l then y * hit T j i y else hit T j i y) fun i => ?_
  have hb : Integrable (fun y => hit T j i y) ν ∧ Integrable (fun y => y * hit T j i y) ν := by
    unfold hit
    split_ifs
    · refine ⟨by simpa only [compl_ind] using (integrable_const 1).sub (int_ind T), ?_⟩
      simpa only [compl_ind, mul_sub, mul_one] using h.sub (int_mul_ind h T)
    · exact ⟨int_ind T, int_mul_ind h T⟩
    · exact ⟨integrable_const 1, by simpa using h⟩
  dsimp only
  split_ifs
  exacts [hb.2, hb.1]

/-- The mean of `√J` for a truncated geometric variable, by the Cauchy–Schwarz inequality. -/
lemma geometric_sqrt {p : ℝ} (hp : 0 < p) (hp1 : p < 1) (n : ℕ) :
    ∑ j ∈ range n, (1 - p) * p ^ j * Real.sqrt j ≤ Real.sqrt (p / (1 - p)) := by
  have hq : 0 < 1 - p := by linarith
  refine Real.le_sqrt_of_sq_le ?_
  have hcs := sum_mul_sq_le_sq_mul_sq (range n) (fun j => Real.sqrt ((1 - p) * p ^ j))
    (fun j => Real.sqrt ((1 - p) * p ^ j) * Real.sqrt j)
  have e0 : ∀ j : ℕ, 0 ≤ (1 - p) * p ^ j := fun j => by positivity
  have e1 : ∀ j : ℕ, Real.sqrt ((1 - p) * p ^ j) * (Real.sqrt ((1 - p) * p ^ j) * Real.sqrt j)
      = (1 - p) * p ^ j * Real.sqrt j := fun j => by rw [← mul_assoc, Real.mul_self_sqrt (e0 j)]
  have e2 : ∀ j : ℕ, (Real.sqrt ((1 - p) * p ^ j) * Real.sqrt j) ^ 2 = (1 - p) * (j * p ^ j) := fun j => by
    rw [mul_pow, Real.sq_sqrt (e0 j), Real.sq_sqrt (Nat.cast_nonneg j)]; ring
  simp only [e1, e2, Real.sq_sqrt (e0 _)] at hcs
  have s1 : ∑ j ∈ range n, (1 - p) * p ^ j ≤ 1 := by
    rw [← mul_sum, geom_sum_eq hp1.ne]
    have : (1 - p) * ((p ^ n - 1) / (p - 1)) = 1 - p ^ n := by
      have : p - 1 ≠ 0 := by linarith
      field_simp; ring
    rw [this]; linarith [pow_pos hp n]
  have s2 : ∑ j ∈ range n, (1 - p) * ((j : ℝ) * p ^ j) ≤ p / (1 - p) := by
    have hn : ‖p‖ < 1 := by rw [Real.norm_of_nonneg hp.le]; exact hp1
    have := sum_le_hasSum (range n) (fun j _ => by positivity) (hasSum_coe_mul_geometric_of_norm_lt_one hn)
    rw [← mul_sum]
    calc (1 - p) * ∑ j ∈ range n, (j : ℝ) * p ^ j ≤ (1 - p) * (p / (1 - p) ^ 2) :=
          mul_le_mul_of_nonneg_left this hq.le
      _ = p / (1 - p) := by field_simp; ring
  have s3 : 0 ≤ ∑ j ∈ range n, (1 - p) * ((j : ℝ) * p ^ j) := sum_nonneg fun j _ => by positivity
  calc _ ≤ _ := hcs
    _ ≤ 1 * (p / (1 - p)) := mul_le_mul s1 s2 s3 zero_le_one
    _ = _ := one_mul _

lemma mul_tail_le_upper (h : Integrable (fun x : ℝ => x) ν) (T : ℝ) : T * tail ν T ≤ upper ν T := by
  unfold tail upper
  rw [← integral_const_mul]
  refine integral_mono ((int_ind T).const_mul T) (int_mul_ind h T) fun x => ?_
  rcases lt_or_ge T x with hx | hx
  · simp [hx, hx.le]
  · simp [not_lt.mpr hx]

/-- **Sequential separation.** `first T j x` is the indicator of `I = j`, so the integral is `E X_I`. -/
theorem sequential_separation (h : Integrable (fun x : ℝ => x) ν) (h0 : ∫ x, x ∂ν = 0) {T ε D : ℝ}
    (hT : 0 < T) (hε : 0 ≤ ε) (hD : 0 ≤ D) (hq0 : 0 < tail ν T) (hq1 : tail ν T < 1)
    (c : Fin n → Fin n → ℝ) (e : Fin n → ℝ) (he : ∀ j, ε ≤ e j)
    (hc : ∀ j, ∑ i ∈ univ.filter (· < j), c j i ^ 2 ≤ D ^ 2) :
    ε * T * (1 - (1 - tail ν T) ^ n) - D * upper ν T / Real.sqrt (tail ν T * (1 - tail ν T))
      ≤ ∫ x, ∑ j, first T j x * (∑ i ∈ univ.filter (· < j), c j i * x i + e j * x j)
          ∂(Measure.pi fun _ : Fin n => ν) := by
  set q := tail ν T with hq
  set a := upper ν T with ha
  obtain ⟨p, hp⟩ : ∃ p, p = 1 - q := ⟨_, rfl⟩
  have hp0 : 0 < p := by linarith
  have hp1 : p < 1 := by linarith
  have hqp : q = 1 - p := by linarith
  have haT : T * q ≤ a := mul_tail_le_upper h T
  have ha0 : 0 ≤ a := (by positivity : 0 ≤ T * q).trans haT
  -- the exact value of the integral
  have hterm : ∀ (j : Fin n) (x : Fin n → ℝ),
      first T j x * (∑ i ∈ univ.filter (· < j), c j i * x i + e j * x j)
        = ∑ i ∈ univ.filter (· < j), c j i * (x i * first T j x) + e j * (x j * first T j x) := by
    intro j x; rw [mul_add, mul_sum]; congr 1
    · exact sum_congr rfl fun i _ => by ring
    · ring
  have hi : ∀ j : Fin n, Integrable (fun x : Fin n → ℝ =>
      ∑ i ∈ univ.filter (· < j), c j i * (x i * first T j x)) (Measure.pi fun _ : Fin n => ν) :=
    fun j => integrable_finset_sum _ fun i _ => (integrable_mul_first h T j i).const_mul _
  have hval : ∫ x, ∑ j, first T j x * (∑ i ∈ univ.filter (· < j), c j i * x i + e j * x j)
        ∂(Measure.pi fun _ : Fin n => ν)
      = ∑ j : Fin n, ((∑ i ∈ univ.filter (· < j), c j i) * (-a * q * p ^ ((j : ℕ) - 1)) + e j * (a * p ^ (j : ℕ))) := by
    have hij : ∀ j : Fin n, Integrable (fun x : Fin n → ℝ => ∑ i ∈ univ.filter (· < j),
        c j i * (x i * first T j x) + e j * (x j * first T j x)) (Measure.pi fun _ : Fin n => ν) :=
      fun j => (hi j).add ((integrable_mul_first h T j j).const_mul _)
    simp only [hterm]
    rw [integral_finset_sum _ fun j _ => hij j]
    refine sum_congr rfl fun j _ => ?_
    rw [integral_add (hi j) ((integrable_mul_first h T j j).const_mul _), integral_const_mul, integral_self,
      integral_finset_sum _ fun i _ => (integrable_mul_first h T j i).const_mul _, sum_mul, hp]
    congr 1
    refine sum_congr rfl fun i hij => ?_
    rw [integral_const_mul, integral_past h h0 T (by simpa using hij)]
  rw [hval, sum_add_distrib]
  -- the gain
  have gain : ε * T * (1 - p ^ n) ≤ ∑ j : Fin n, e j * (a * p ^ (j : ℕ)) := by
    have g1 : ∑ j : Fin n, p ^ (j : ℕ) = (1 - p ^ n) / q := by
      rw [Fin.sum_univ_eq_sum_range (fun j => p ^ j) n, geom_sum_eq hp1.ne, hqp, ← neg_sub (p ^ n), ← neg_sub p,
        neg_div_neg_eq]
    have hpn : 0 ≤ 1 - p ^ n := by linarith [pow_le_one₀ (n := n) hp0.le hp1.le]
    calc ε * T * (1 - p ^ n) = ε * ((T * q) * ((1 - p ^ n) / q)) := by field_simp; ring
      _ ≤ ε * (a * ((1 - p ^ n) / q)) := by gcongr
      _ = ∑ j : Fin n, ε * (a * p ^ (j : ℕ)) := by rw [← mul_sum, ← mul_sum, g1]
      _ ≤ _ := sum_le_sum fun j _ => mul_le_mul_of_nonneg_right (he j) (by positivity)
  -- the loss
  have cs : ∀ j : Fin n, ∑ i ∈ univ.filter (· < j), c j i ≤ D * Real.sqrt (j : ℕ) := by
    intro j
    have h1 := sum_mul_sq_le_sq_mul_sq (univ.filter (· < j)) (fun i => c j i) (fun _ => (1 : ℝ))
    simp only [mul_one, one_pow, sum_const, card_lt, nsmul_eq_mul] at h1
    have h2 : (∑ i ∈ univ.filter (· < j), c j i) ^ 2 ≤ (D * Real.sqrt (j : ℕ)) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt (Nat.cast_nonneg _)]
      exact h1.trans (mul_le_mul_of_nonneg_right (hc j) (Nat.cast_nonneg _))
    exact (le_abs_self _).trans (abs_le_of_sq_le_sq h2 (by positivity))
  have loss : -(D * a / Real.sqrt (q * p))
      ≤ ∑ j : Fin n, (∑ i ∈ univ.filter (· < j), c j i) * (-a * q * p ^ ((j : ℕ) - 1)) := by
    have l1 : ∀ j : Fin n, -((D * a / p) * ((1 - p) * p ^ (j : ℕ) * Real.sqrt (j : ℕ)))
        ≤ (∑ i ∈ univ.filter (· < j), c j i) * (-a * q * p ^ ((j : ℕ) - 1)) := by
      intro j
      have h1 : (∑ i ∈ univ.filter (· < j), c j i) * (a * q * p ^ ((j : ℕ) - 1))
          ≤ D * Real.sqrt (j : ℕ) * (a * q * p ^ ((j : ℕ) - 1)) :=
        mul_le_mul_of_nonneg_right (cs j) (by positivity)
      have h2 : D * Real.sqrt (j : ℕ) * (a * q * p ^ ((j : ℕ) - 1))
          = (D * a / p) * ((1 - p) * p ^ (j : ℕ) * Real.sqrt (j : ℕ)) := by
        rcases Nat.eq_zero_or_pos (j : ℕ) with h | h
        · simp [h]
        · obtain ⟨m, hm⟩ : ∃ m, (j : ℕ) = m + 1 := ⟨(j : ℕ) - 1, by omega⟩
          rw [hm, Nat.add_sub_cancel, pow_succ, ← hqp]; field_simp; ring
      linarith
    refine le_trans ?_ (sum_le_sum fun j _ => l1 j)
    rw [sum_neg_distrib, ← mul_sum,
      Fin.sum_univ_eq_sum_range (fun j => (1 - p) * p ^ j * Real.sqrt (j : ℕ)) n]
    refine neg_le_neg ?_
    calc (D * a / p) * ∑ j ∈ range n, (1 - p) * p ^ j * Real.sqrt (j : ℕ)
        ≤ (D * a / p) * Real.sqrt (p / (1 - p)) :=
          mul_le_mul_of_nonneg_left (geometric_sqrt hp0 hp1 n) (by positivity)
      _ = D * a / Real.sqrt (q * p) := by
          rw [← hqp, Real.sqrt_div hp0.le, Real.sqrt_mul hq0.le]
          have h1 : Real.sqrt p * Real.sqrt p = p := Real.mul_self_sqrt hp0.le
          have h2 : Real.sqrt p ≠ 0 := (Real.sqrt_pos.mpr hp0).ne'
          have h3 : Real.sqrt q ≠ 0 := (Real.sqrt_pos.mpr hq0).ne'
          rw [div_mul_div_comm, div_eq_div_iff (by positivity) (by positivity)]
          linear_combination (D * a * Real.sqrt q) * h1
  rw [← hp]
  linarith

/-- For the standard normal law the constant `a` is the density at `T`. -/
theorem upper_gaussian (T : ℝ) :
    upper (ProbabilityTheory.gaussianReal 0 1) T = ProbabilityTheory.gaussianPDFReal 0 1 T := by
  set k : ℝ := (Real.sqrt (2 * Real.pi))⁻¹ with hk
  have hpdf : ∀ x, ProbabilityTheory.gaussianPDFReal 0 1 x = k * Real.exp (-(1 / 2) * x ^ 2) := by
    intro x
    simp only [ProbabilityTheory.gaussianPDFReal, NNReal.coe_one, mul_one, sub_zero, hk]
    congr 2; ring
  unfold upper
  rw [ProbabilityTheory.integral_gaussianReal_eq_integral_smul one_ne_zero]
  have e : (fun x : ℝ => ProbabilityTheory.gaussianPDFReal 0 1 x • (x * if T < x then (1 : ℝ) else 0))
      = (Set.Ioi T).indicator fun x => k * (x * Real.exp (-(1 / 2) * x ^ 2)) := by
    funext x
    by_cases hx : T < x
    · simp only [Set.indicator, Set.mem_Ioi, hx, if_true, hpdf, smul_eq_mul]; ring
    · simp [Set.indicator, hx]
  rw [e, integral_indicator measurableSet_Ioi]
  have hd : ∀ x ∈ Set.Ici T, HasDerivAt (fun x : ℝ => -(k * Real.exp (-(1 / 2) * x ^ 2)))
      (k * (x * Real.exp (-(1 / 2) * x ^ 2))) x := by
    intro x _
    have h1 : HasDerivAt (fun x : ℝ => -(1 / 2) * x ^ 2) (-(1 / 2) * (2 * x)) x := by
      simpa using (hasDerivAt_pow 2 x).const_mul (-(1 / 2) : ℝ)
    convert (h1.exp.const_mul k).neg using 1
    ring
  have hi : IntegrableOn (fun x : ℝ => k * (x * Real.exp (-(1 / 2) * x ^ 2))) (Set.Ioi T) :=
    ((integrable_mul_exp_neg_mul_sq (by norm_num : (0 : ℝ) < 1 / 2)).const_mul k).integrableOn
  have ht : Filter.Tendsto (fun x : ℝ => -(k * Real.exp (-(1 / 2) * x ^ 2))) Filter.atTop (nhds 0) := by
    have h1 : Filter.Tendsto (fun x : ℝ => -(1 / 2) * x ^ 2) Filter.atTop Filter.atBot :=
      (Filter.tendsto_pow_atTop two_ne_zero).const_mul_atTop_of_neg (by norm_num)
    simpa using ((Real.tendsto_exp_atBot.comp h1).const_mul k).neg
  rw [integral_Ioi_of_hasDerivAt_of_tendsto' hd hi ht, hpdf]
  ring

omit [IsProbabilityMeasure ν] in
lemma tail_eq (T : ℝ) : tail ν T = ν.real (Set.Ioi T) := by
  have : (fun x : ℝ => if T < x then (1 : ℝ) else 0) = (Set.Ioi T).indicator fun _ => 1 := by
    funext x; simp [Set.indicator]
  unfold tail
  rw [this, integral_indicator measurableSet_Ioi]; simp

lemma tail_gaussian_pos (T : ℝ) : 0 < tail (ProbabilityTheory.gaussianReal 0 1) T := by
  rw [tail_eq, measureReal_def, ENNReal.toReal_pos_iff]
  refine ⟨pos_iff_ne_zero.mpr fun h => ?_, measure_lt_top _ _⟩
  have := ProbabilityTheory.gaussianReal_absolutelyContinuous' 0 one_ne_zero h
  simp at this

lemma tail_gaussian_lt_one (T : ℝ) : tail (ProbabilityTheory.gaussianReal 0 1) T < 1 := by
  have h1 : tail (ProbabilityTheory.gaussianReal 0 1) T
      = 1 - (ProbabilityTheory.gaussianReal 0 1).real (Set.Iic T) := by
    rw [tail_eq, ← Set.compl_Iic, measureReal_compl measurableSet_Iic]; simp
  have h2 : 0 < (ProbabilityTheory.gaussianReal 0 1).real (Set.Iic T) := by
    rw [measureReal_def, ENNReal.toReal_pos_iff]
    refine ⟨pos_iff_ne_zero.mpr fun h => ?_, measure_lt_top _ _⟩
    have := ProbabilityTheory.gaussianReal_absolutelyContinuous' 0 one_ne_zero h
    simp at this
  linarith

/-- **Lemma 3 for standard normal innovations**, with no hypothesis left on the law. -/
theorem sequential_separation_gaussian {T ε D : ℝ} (hT : 0 < T) (hε : 0 ≤ ε) (hD : 0 ≤ D)
    (c : Fin n → Fin n → ℝ) (e : Fin n → ℝ) (he : ∀ j, ε ≤ e j)
    (hc : ∀ j, ∑ i ∈ univ.filter (· < j), c j i ^ 2 ≤ D ^ 2) :
    let q := tail (ProbabilityTheory.gaussianReal 0 1) T
    ε * T * (1 - (1 - q) ^ n) - D * ProbabilityTheory.gaussianPDFReal 0 1 T / Real.sqrt (q * (1 - q))
      ≤ ∫ x, ∑ j, first T j x * (∑ i ∈ univ.filter (· < j), c j i * x i + e j * x j)
          ∂(Measure.pi fun _ : Fin n => ProbabilityTheory.gaussianReal 0 1) := by
  intro q
  rw [← upper_gaussian]
  exact sequential_separation
    (by simpa using (ProbabilityTheory.memLp_id_gaussianReal (μ := 0) (v := 1) 1).integrable le_rfl)
    ProbabilityTheory.integral_id_gaussianReal hT hε hD (tail_gaussian_pos T) (tail_gaussian_lt_one T) c e he hc

end RoundLaw
