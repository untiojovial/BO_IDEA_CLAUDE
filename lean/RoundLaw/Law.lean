import Mathlib

/-!
# The round law (Theorem 1 of the paper) and Corollaries 1 and 2

`X` is the space of innovations of one round and `ν` their law. A path is `ω : ι → X`, one innovation
per round. `G t ω x` is the payoff that the innovation `x` of round `t` contributes when the policy has
seen the path `ω` (for a Gaussian prior, `G t ω x = ⟪c_t(ω), x⟫`). The only property used is that it is
centred: `∫ x, G t ω x ∂ν = 0`.

Each round carries a pair `(ξ, ξ')`: the real innovation and an independent copy. The policy compiled to
the set `A` of real rounds sees `ξ t` for `t ∈ A` and `ξ' t` otherwise. The payoff always uses `ξ`.
-/

open MeasureTheory Finset

namespace RoundLaw

variable {ι X : Type*} [Fintype ι] [DecidableEq ι] [MeasurableSpace X]

/-- The path seen by the policy whose real rounds are `A`. -/
def seen (A : Finset ι) (p : ι → X × X) : ι → X := fun i => if i ∈ A then (p i).1 else (p i).2

/-- Expected payoff of the policy compiled to the real rounds `A`. -/
noncomputable def value (ν : Measure X) (G : ι → (ι → X) → X → ℝ) (A : Finset ι) : ℝ :=
  ∫ p, ∑ t, G t (seen A p) (p t).1 ∂(Measure.pi fun _ : ι => ν.prod ν)

/-- Contribution of round `t` to the payoff of the original policy. -/
noncomputable def contribution (ν : Measure X) (G : ι → (ι → X) → X → ℝ) (t : ι) : ℝ :=
  ∫ ω, G t ω (ω t) ∂(Measure.pi fun _ : ι => ν)

/-- Exchange the two copies in every round outside `A`. -/
def exch (A : Finset ι) (p : ι → X × X) : ι → X × X := fun i => if i ∈ A then p i else (p i).swap

variable (ν : Measure X) [IsProbabilityMeasure ν]

lemma measurePreserving_exch (A : Finset ι) :
    MeasurePreserving (exch (X := X) A) (Measure.pi fun _ : ι => ν.prod ν)
      (Measure.pi fun _ : ι => ν.prod ν) := by
  have h : ∀ i : ι, MeasurePreserving (fun q : X × X => if i ∈ A then q else q.swap)
      (ν.prod ν) (ν.prod ν) := by
    intro i
    by_cases hi : i ∈ A
    · simpa [hi] using MeasurePreserving.id (ν.prod ν)
    · simpa [hi] using (Measure.measurePreserving_swap (μ := ν) (ν := ν))
  exact measurePreserving_pi (fun _ : ι => ν.prod ν) (fun _ : ι => ν.prod ν) h

omit [DecidableEq ι] in
lemma measurePreserving_first : MeasurePreserving (Prod.fst : (ι → X) × (ι → X) → (ι → X))
    ((Measure.pi fun _ : ι => ν).prod (Measure.pi fun _ : ι => ν)) (Measure.pi fun _ : ι => ν) :=
  ⟨measurable_fst, by rw [Measure.map_fst_prod]; simp⟩

lemma measurePreserving_coord (t : ι) :
    MeasurePreserving (fun ω : ι → X => ω t) (Measure.pi fun _ : ι => ν) ν := by
  refine ⟨measurable_pi_apply t, ?_⟩
  ext s hs
  rw [Measure.map_apply (measurable_pi_apply t) hs]
  have : (fun ω : ι → X => ω t) ⁻¹' s = Set.univ.pi (Function.update (fun _ => Set.univ) t s) := by
    ext ω
    simp only [Set.mem_preimage, Set.mem_pi, Set.mem_univ, true_implies]
    constructor
    · intro h i
      by_cases hi : i = t
      · subst hi; simpa using h
      · simp [Function.update_of_ne hi]
    · intro h; simpa using h t
  rw [this, Measure.pi_pi, Finset.prod_eq_single t]
  · simp
  · intro i _ hi; simp [Function.update_of_ne hi]
  · intro h; exact absurd (Finset.mem_univ t) h

omit [DecidableEq ι] in
lemma measurePreserving_split :
    MeasurePreserving (fun p : ι → X × X => ((fun i => (p i).1), (fun i => (p i).2)))
      (Measure.pi fun _ : ι => ν.prod ν)
      ((Measure.pi fun _ : ι => ν).prod (Measure.pi fun _ : ι => ν)) :=
  measurePreserving_arrowProdEquivProdArrow X X ι (fun _ => ν) (fun _ => ν)

variable {ν} {G : ι → (ι → X) → X → ℝ}

omit [DecidableEq ι] in
/-- A real round keeps its contribution. -/
lemma integrable_real {t : ι} (h : Integrable (fun ω : ι → X => G t ω (ω t)) (Measure.pi fun _ => ν)) :
    Integrable (fun p : ι → X × X => G t (fun i => (p i).1) (p t).1)
      (Measure.pi fun _ : ι => ν.prod ν) := by
  have hf : MeasurePreserving (fun p : ι → X × X => fun i => (p i).1)
      (Measure.pi fun _ : ι => ν.prod ν) (Measure.pi fun _ : ι => ν) :=
    (measurePreserving_first ν).comp (measurePreserving_split ν)
  exact (hf.integrable_comp h.aestronglyMeasurable).mpr h

omit [DecidableEq ι] in
lemma integral_real {t : ι} (h : Integrable (fun ω : ι → X => G t ω (ω t)) (Measure.pi fun _ => ν)) :
    ∫ p, G t (fun i => (p i).1) (p t).1 ∂(Measure.pi fun _ : ι => ν.prod ν) = contribution ν G t := by
  have hf : MeasurePreserving (fun p : ι → X × X => fun i => (p i).1)
      (Measure.pi fun _ : ι => ν.prod ν) (Measure.pi fun _ : ι => ν) :=
    (measurePreserving_first ν).comp (measurePreserving_split ν)
  have h' : AEStronglyMeasurable (fun ω : ι → X => G t ω (ω t))
      (Measure.map (fun p : ι → X × X => fun i => (p i).1) (Measure.pi fun _ : ι => ν.prod ν)) := by
    rw [hf.map_eq]; exact h.aestronglyMeasurable
  unfold contribution
  rw [← hf.map_eq, integral_map hf.measurable.aemeasurable h']

/-- The pair (path seen, independent real innovation of round `t`). -/
lemma measurePreserving_fresh (t : ι) :
    MeasurePreserving (fun p : ι → X × X => ((fun i => (p i).1), (p t).2))
      (Measure.pi fun _ : ι => ν.prod ν) ((Measure.pi fun _ : ι => ν).prod ν) := by
  have h := (MeasurePreserving.id (Measure.pi fun _ : ι => ν)).prod
    (measurePreserving_coord ν t)
  exact h.comp (measurePreserving_split ν)

lemma integrable_fresh {t : ι}
    (h : Integrable (fun q : (ι → X) × X => G t q.1 q.2) ((Measure.pi fun _ => ν).prod ν)) :
    Integrable (fun p : ι → X × X => G t (fun i => (p i).1) (p t).2)
      (Measure.pi fun _ : ι => ν.prod ν) :=
  ((measurePreserving_fresh t).integrable_comp h.aestronglyMeasurable).mpr h

/-- A hallucinated round contributes nothing. -/
lemma integral_fresh {t : ι}
    (h : Integrable (fun q : (ι → X) × X => G t q.1 q.2) ((Measure.pi fun _ => ν).prod ν))
    (h0 : ∀ ω, ∫ x, G t ω x ∂ν = 0) :
    ∫ p, G t (fun i => (p i).1) (p t).2 ∂(Measure.pi fun _ : ι => ν.prod ν) = 0 := by
  have hf := measurePreserving_fresh (ν := ν) t
  have h' : AEStronglyMeasurable (fun q : (ι → X) × X => G t q.1 q.2)
      (Measure.map (fun p : ι → X × X => ((fun i => (p i).1), (p t).2))
        (Measure.pi fun _ : ι => ν.prod ν)) := by
    rw [hf.map_eq]; exact h.aestronglyMeasurable
  have e : ∫ p, G t (fun i => (p i).1) (p t).2 ∂(Measure.pi fun _ : ι => ν.prod ν)
      = ∫ q, G t q.1 q.2 ∂((Measure.pi fun _ : ι => ν).prod ν) := by
    rw [← hf.map_eq, integral_map hf.measurable.aemeasurable h']
  rw [e, integral_prod _ h]
  simp [h0]

/-- **Hallucination identity.** The value of the compiled policy is the sum of the contributions of
its real rounds. -/
theorem value_eq_sum (A : Finset ι)
    (h1 : ∀ t, Integrable (fun ω : ι → X => G t ω (ω t)) (Measure.pi fun _ => ν))
    (h2 : ∀ t, Integrable (fun q : (ι → X) × X => G t q.1 q.2) ((Measure.pi fun _ => ν).prod ν))
    (h0 : ∀ t ω, ∫ x, G t ω x ∂ν = 0) :
    value ν G A = ∑ t ∈ A, contribution ν G t := by
  -- the summand of round `t`, written after the exchange of copies
  let F : ι → (ι → X × X) → ℝ := fun t p =>
    if t ∈ A then G t (fun i => (p i).1) (p t).1 else G t (fun i => (p i).1) (p t).2
  have hF : ∀ t, Integrable (F t) (Measure.pi fun _ : ι => ν.prod ν) := by
    intro t
    by_cases ht : t ∈ A
    · simpa [F, ht] using integrable_real (h1 t)
    · simpa [F, ht] using integrable_fresh (h2 t)
  have hx := measurePreserving_exch (X := X) ν A
  have key : ∀ t p, G t (seen A p) (p t).1 = F t (exch A p) := by
    intro t p
    have hs : (fun i => (exch A p i).1) = seen A p := by
      funext i; by_cases hi : i ∈ A <;> simp [exch, seen, hi]
    by_cases ht : t ∈ A <;> simp only [F, ht, if_true, if_false, hs] <;> simp [exch, ht]
  have hc : ∀ t, ∫ p, F t (exch A p) ∂(Measure.pi fun _ : ι => ν.prod ν)
      = ∫ p, F t p ∂(Measure.pi fun _ : ι => ν.prod ν) := by
    intro t
    have h' : AEStronglyMeasurable (F t)
        (Measure.map (exch A) (Measure.pi fun _ : ι => ν.prod ν)) := by
      rw [hx.map_eq]; exact (hF t).aestronglyMeasurable
    conv_rhs => rw [← hx.map_eq]
    rw [integral_map hx.measurable.aemeasurable h']
  have hi : ∀ t ∈ (univ : Finset ι), Integrable (fun p => F t (exch A p))
      (Measure.pi fun _ : ι => ν.prod ν) :=
    fun t _ => (hx.integrable_comp (hF t).aestronglyMeasurable).mpr (hF t)
  unfold value
  simp only [key]
  rw [integral_finset_sum _ hi]
  simp only [hc]
  rw [← Finset.sum_filter_add_sum_filter_not univ (· ∈ A)]
  have z : ∑ t ∈ univ.filter (fun t => ¬ t ∈ A), ∫ p, F t p ∂(Measure.pi fun _ : ι => ν.prod ν) = 0 := by
    refine Finset.sum_eq_zero (fun t ht => ?_)
    have ht' : t ∉ A := (Finset.mem_filter.mp ht).2
    simpa [F, ht'] using integral_fresh (h2 t) (h0 t)
  rw [z, add_zero, Finset.filter_mem_eq_inter, Finset.univ_inter]
  refine Finset.sum_congr rfl (fun t ht => ?_)
  simpa [F, ht] using integral_real (h1 t)

/-- Among `r` of `n` numbers one can keep at least the fraction `r / n` of the sum. -/
lemma exists_subset_sum_ge {α : Type*} [DecidableEq α] (T : α → ℝ) (S : Finset α) (r : ℕ) (hr : r ≤ S.card) :
    ∃ A ⊆ S, A.card = r ∧ (r : ℝ) * ∑ t ∈ S, T t ≤ (S.card : ℝ) * ∑ t ∈ A, T t := by
  induction' h : S.card - r with d ih generalizing r
  · have : r = S.card := by omega
    exact ⟨S, Subset.rfl, this.symm, by rw [this]⟩
  · obtain ⟨B, hBS, hBc, hB⟩ := ih (r + 1) (by omega) (by omega)
    have hne : B.Nonempty := Finset.card_pos.mp (by omega)
    obtain ⟨i, hi, hmin⟩ := B.exists_min_image T hne
    have hm : ((r : ℝ) + 1) * T i ≤ ∑ t ∈ B, T t := by
      have := Finset.card_nsmul_le_sum B T (T i) hmin
      rw [hBc] at this
      simpa [nsmul_eq_mul] using this
    refine ⟨B.erase i, (Finset.erase_subset _ _).trans hBS, by rw [Finset.card_erase_of_mem hi, hBc]; rfl, ?_⟩
    have he : ∑ t ∈ B.erase i, T t = ∑ t ∈ B, T t - T i := by
      rw [← Finset.add_sum_erase B T hi]; ring
    rw [he]
    push_cast at hB
    have hr0 : (0 : ℝ) ≤ r := Nat.cast_nonneg r
    have hS0 : (0 : ℝ) ≤ S.card := Nat.cast_nonneg _
    have hpos : (0 : ℝ) < (r : ℝ) + 1 := by linarith
    -- r ΣS = r/(r+1) (r+1) ΣS ≤ r/(r+1) |S| ΣB ≤ |S| (ΣB - T i)
    have a1 : (r : ℝ) * (((r : ℝ) + 1) * ∑ t ∈ S, T t) ≤ r * ((S.card : ℝ) * ∑ t ∈ B, T t) :=
      mul_le_mul_of_nonneg_left hB hr0
    have a2 : (S.card : ℝ) * (((r : ℝ) + 1) * T i) ≤ S.card * ∑ t ∈ B, T t :=
      mul_le_mul_of_nonneg_left hm hS0
    have : ((r : ℝ) + 1) * (r * ∑ t ∈ S, T t) ≤ (r + 1) * (S.card * (∑ t ∈ B, T t - T i)) := by nlinarith
    exact le_of_mul_le_mul_left this hpos

/-- **Round law.** Some choice of `r` real rounds keeps at least the fraction `r / R` of the value of
the original policy, whose value is `value ν G univ`. -/
theorem round_law (r : ℕ) (hr : r ≤ Fintype.card ι)
    (h1 : ∀ t, Integrable (fun ω : ι → X => G t ω (ω t)) (Measure.pi fun _ => ν))
    (h2 : ∀ t, Integrable (fun q : (ι → X) × X => G t q.1 q.2) ((Measure.pi fun _ => ν).prod ν))
    (h0 : ∀ t ω, ∫ x, G t ω x ∂ν = 0) :
    ∃ A : Finset ι, A.card = r ∧
      (r : ℝ) * value ν G univ ≤ (Fintype.card ι : ℝ) * value ν G A := by
  obtain ⟨A, -, hc, hA⟩ := exists_subset_sum_ge (contribution ν G) univ r (by simpa using hr)
  exact ⟨A, hc, by rw [value_eq_sum univ h1 h2 h0, value_eq_sum A h1 h2 h0]; simpa using hA⟩

/-- **Batch size** (Corollary 1). If the sets `P 1, …, P b` partition the rounds, one of the compiled
policies has at least the fraction `1 / b` of the value. -/
theorem batch_law {b : ℕ} (hb : 0 < b) (P : Fin b → Finset ι) (hP : ∀ t, ∃! j, t ∈ P j)
    (h1 : ∀ t, Integrable (fun ω : ι → X => G t ω (ω t)) (Measure.pi fun _ => ν))
    (h2 : ∀ t, Integrable (fun q : (ι → X) × X => G t q.1 q.2) ((Measure.pi fun _ => ν).prod ν))
    (h0 : ∀ t ω, ∫ x, G t ω x ∂ν = 0) :
    ∃ j, value ν G univ ≤ b * value ν G (P j) := by
  have e : value ν G univ = ∑ j, value ν G (P j) := by
    simp only [value_eq_sum _ h1 h2 h0]
    have : ∀ j, ∑ t ∈ P j, contribution ν G t = ∑ t, if t ∈ P j then contribution ν G t else 0 := by
      intro j; rw [← sum_filter]; congr 1; ext; simp
    simp only [this]
    rw [sum_comm]
    refine sum_congr rfl fun t _ => ?_
    obtain ⟨j, hj, hu⟩ := hP t
    rw [sum_eq_single j (fun i _ hi => if_neg fun h => hi (hu i h)) (by simp), if_pos hj]
  haveI : Nonempty (Fin b) := ⟨⟨0, hb⟩⟩
  obtain ⟨j, -, hj⟩ := exists_max_image univ (fun j => value ν G (P j)) univ_nonempty
  refine ⟨j, ?_⟩
  have := sum_le_card_nsmul univ (fun j => value ν G (P j)) _ fun i _ => hj i (mem_univ i)
  rw [e]; simpa [nsmul_eq_mul] using this

/-- **Keeping the last round** (Corollary 2). If the last round has a nonnegative contribution, some
choice of `r` real rounds that contains it keeps the fraction `(r - 1) / (R - 1)`. -/
theorem last_round_law (l : ι) (r : ℕ) (hr1 : 1 ≤ r) (hr : r ≤ Fintype.card ι)
    (hl : 0 ≤ contribution ν G l)
    (h1 : ∀ t, Integrable (fun ω : ι → X => G t ω (ω t)) (Measure.pi fun _ => ν))
    (h2 : ∀ t, Integrable (fun q : (ι → X) × X => G t q.1 q.2) ((Measure.pi fun _ => ν).prod ν))
    (h0 : ∀ t ω, ∫ x, G t ω x ∂ν = 0) :
    ∃ A : Finset ι, l ∈ A ∧ A.card = r ∧
      ((r : ℝ) - 1) * value ν G univ ≤ ((Fintype.card ι : ℝ) - 1) * value ν G A := by
  have hc : (univ.erase l : Finset ι).card = Fintype.card ι - 1 := by
    rw [card_erase_of_mem (mem_univ l), card_univ]
  obtain ⟨B, hB, hBc, hs⟩ := exists_subset_sum_ge (contribution ν G) (univ.erase l) (r - 1) (by omega)
  have hlB : l ∉ B := fun h => (mem_erase.mp (hB h)).1 rfl
  refine ⟨insert l B, mem_insert_self l B, by rw [card_insert_of_notMem hlB, hBc]; omega, ?_⟩
  rw [value_eq_sum univ h1 h2 h0, value_eq_sum _ h1 h2 h0, sum_insert hlB, ← add_sum_erase univ _ (mem_univ l)]
  rw [hc, Nat.cast_sub hr1, Nat.cast_sub (hr1.trans hr)] at hs
  push_cast at hs
  have : (r : ℝ) ≤ Fintype.card ι := by exact_mod_cast hr
  nlinarith

end RoundLaw
