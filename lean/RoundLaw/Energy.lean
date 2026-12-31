import Mathlib

/-!
# The energy inequality (Lemma 4 of the paper)

`h` is the chosen payoff and `u t` the projection of the `t`th innovation `ζ t` onto the space `H` of
payoffs. The design up to round `t` is known before round `t`, so `u t` is measurable with respect to
the past `ℱ t`. No Gaussianity is used: only that `ζ t` has conditional mean `0` and conditional
second moment `1`.
-/

open MeasureTheory Finset

namespace RoundLaw

variable {Ω H : Type*} {m0 : MeasurableSpace Ω} {μ : Measure Ω} [IsProbabilityMeasure μ]
  [NormedAddCommGroup H] [InnerProductSpace ℝ H]

local notation "⟪" x ", " y "⟫" => inner ℝ x y

/-- The martingale `∑ ζ t • u t`. -/
def energyMart (ζ : ℕ → Ω → ℝ) (u : ℕ → Ω → H) (n : ℕ) (ω : Ω) : H := ∑ t ∈ range n, ζ t ω • u t ω

variable {ℱ : ℕ → MeasurableSpace Ω} {ζ : ℕ → Ω → ℝ} {u : ℕ → Ω → H} {ρ ε : ℝ}

lemma energyMart_bound (hle : ∀ t, ℱ t ≤ m0) (hmono : Monotone ℱ)
    (hζ : ∀ t, StronglyMeasurable[ℱ (t + 1)] (ζ t)) (hζ2 : ∀ t, MemLp (ζ t) 2 μ)
    (h0 : ∀ t, μ[ζ t|ℱ t] =ᵐ[μ] 0) (h1 : ∀ t, μ[fun ω => ζ t ω ^ 2|ℱ t] =ᵐ[μ] fun _ => 1)
    (hu : ∀ t, StronglyMeasurable[ℱ t] (u t)) (hρ : ∀ t ω, ‖u t ω‖ ^ 2 ≤ ρ) (n : ℕ) :
    StronglyMeasurable[ℱ n] (energyMart ζ u n) ∧ MemLp (energyMart ζ u n) 2 μ ∧
      ∫ ω, ‖energyMart ζ u n ω‖ ^ 2 ∂μ ≤ n * ρ := by
  have hbd : ∀ t ω, ‖u t ω‖ ≤ Real.sqrt ρ := fun t ω => Real.le_sqrt_of_sq_le (hρ t ω)
  induction n with
  | zero =>
    have : energyMart ζ u 0 = fun _ => (0 : H) := by funext ω; simp [energyMart]
    rw [this]
    exact ⟨stronglyMeasurable_const, memLp_const 0, by simp⟩
  | succ n ih =>
    obtain ⟨ihm, ihL, ihb⟩ := ih
    have hs : energyMart ζ u (n + 1) = fun ω => energyMart ζ u n ω + ζ n ω • u n ω := by
      funext ω; simp [energyMart, sum_range_succ]
    have hu' : StronglyMeasurable (u n) := (hu n).mono (hle n)
    have hstep : MemLp (fun ω => ζ n ω • u n ω) 2 μ := by
      refine MemLp.of_le_mul (c := Real.sqrt ρ) (hζ2 n) ((hζ2 n).1.smul hu'.aestronglyMeasurable) ?_
      refine Filter.Eventually.of_forall fun ω => ?_
      rw [norm_smul, mul_comm]
      exact mul_le_mul_of_nonneg_right (hbd n ω) (norm_nonneg _)
    rw [hs]
    refine ⟨(ihm.mono (hmono (Nat.le_succ n))).add ((hζ n).smul ((hu n).mono (hmono (Nat.le_succ n)))),
      ihL.add hstep, ?_⟩
    -- the cross term
    have hcm : StronglyMeasurable[ℱ n] fun ω => ⟪energyMart ζ u n ω, u n ω⟫ := ihm.inner (hu n)
    have hcL : MemLp (fun ω => ⟪energyMart ζ u n ω, u n ω⟫) 2 μ := by
      refine MemLp.of_le_mul (c := Real.sqrt ρ) ihL (hcm.mono (hle n)).aestronglyMeasurable ?_
      refine Filter.Eventually.of_forall fun ω => ?_
      calc ‖⟪energyMart ζ u n ω, u n ω⟫‖ ≤ ‖energyMart ζ u n ω‖ * ‖u n ω‖ := norm_inner_le_norm _ _
        _ ≤ ‖energyMart ζ u n ω‖ * Real.sqrt ρ := mul_le_mul_of_nonneg_left (hbd n ω) (norm_nonneg _)
        _ = _ := mul_comm _ _
    have hci : Integrable ((fun ω => ⟪energyMart ζ u n ω, u n ω⟫) * ζ n) μ :=
      MemLp.integrable_mul hcL (hζ2 n)
    have hcross : ∫ ω, ⟪energyMart ζ u n ω, u n ω⟫ * ζ n ω ∂μ = 0 := by
      have e := condExp_mul_of_stronglyMeasurable_left hcm hci ((hζ2 n).integrable one_le_two)
      have : ∫ ω, ((fun ω => ⟪energyMart ζ u n ω, u n ω⟫) * ζ n) ω ∂μ = 0 := by
        rw [← integral_condExp (hle n), integral_congr_ae e]
        rw [integral_congr_ae (g := fun _ => (0 : ℝ))]
        · simp
        · filter_upwards [h0 n] with ω hω
          simp [hω]
      simpa using this
    -- the square term
    have hsqi : Integrable (fun ω => ζ n ω ^ 2) μ := (hζ2 n).integrable_sq
    have hnm : StronglyMeasurable[ℱ n] fun ω => ‖u n ω‖ ^ 2 := (hu n).norm.pow 2
    have hqi : Integrable ((fun ω => ‖u n ω‖ ^ 2) * fun ω => ζ n ω ^ 2) μ := by
      refine Integrable.bdd_mul' (c := ρ) hsqi (hnm.mono (hle n)).aestronglyMeasurable ?_
      exact Filter.Eventually.of_forall fun ω => by
        rw [Real.norm_of_nonneg (sq_nonneg _)]; exact hρ n ω
    have hsq : ∫ ω, ‖u n ω‖ ^ 2 * ζ n ω ^ 2 ∂μ ≤ ρ := by
      have e := condExp_mul_of_stronglyMeasurable_left hnm hqi hsqi
      have : ∫ ω, ((fun ω => ‖u n ω‖ ^ 2) * fun ω => ζ n ω ^ 2) ω ∂μ = ∫ ω, ‖u n ω‖ ^ 2 ∂μ := by
        rw [← integral_condExp (hle n), integral_congr_ae e]
        refine integral_congr_ae ?_
        filter_upwards [h1 n] with ω hω
        simp [hω]
      calc ∫ ω, ‖u n ω‖ ^ 2 * ζ n ω ^ 2 ∂μ = ∫ ω, ‖u n ω‖ ^ 2 ∂μ := by simpa using this
        _ ≤ ∫ _ω, ρ ∂μ := by
          refine integral_mono_of_nonneg (Filter.Eventually.of_forall fun ω => sq_nonneg _)
            (integrable_const _) (Filter.Eventually.of_forall fun ω => hρ n ω)
        _ = ρ := by simp
    have hexp : ∀ ω, ‖energyMart ζ u n ω + ζ n ω • u n ω‖ ^ 2 = ‖energyMart ζ u n ω‖ ^ 2
        + 2 * (⟪energyMart ζ u n ω, u n ω⟫ * ζ n ω) + ‖u n ω‖ ^ 2 * ζ n ω ^ 2 := by
      intro ω
      rw [norm_add_sq_real, inner_smul_right, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]; ring
    have i1 : Integrable (fun ω => ‖energyMart ζ u n ω‖ ^ 2) μ := ihL.integrable_norm_pow two_ne_zero
    have i2 : Integrable (fun ω => 2 * (⟪energyMart ζ u n ω, u n ω⟫ * ζ n ω)) μ := hci.const_mul 2
    simp only [hexp]
    have e1 : ∫ ω, (‖energyMart ζ u n ω‖ ^ 2 + 2 * (⟪energyMart ζ u n ω, u n ω⟫ * ζ n ω)
        + ‖u n ω‖ ^ 2 * ζ n ω ^ 2) ∂μ = ∫ ω, (‖energyMart ζ u n ω‖ ^ 2
        + 2 * (⟪energyMart ζ u n ω, u n ω⟫ * ζ n ω)) ∂μ + ∫ ω, ‖u n ω‖ ^ 2 * ζ n ω ^ 2 ∂μ :=
      integral_add (i1.add i2) hqi
    rw [e1, integral_add i1 i2, integral_const_mul, hcross]
    push_cast
    linarith

/-- **Energy inequality.** The total contribution of `n` rounds to a payoff of norm at most `ε` is at
most `ε √(n ρ)`, if every innovation carries at most the fraction `ρ` of signal. -/
theorem energy (hle : ∀ t, ℱ t ≤ m0) (hmono : Monotone ℱ)
    (hζ : ∀ t, StronglyMeasurable[ℱ (t + 1)] (ζ t)) (hζ2 : ∀ t, MemLp (ζ t) 2 μ)
    (h0 : ∀ t, μ[ζ t|ℱ t] =ᵐ[μ] 0) (h1 : ∀ t, μ[fun ω => ζ t ω ^ 2|ℱ t] =ᵐ[μ] fun _ => 1)
    (hu : ∀ t, StronglyMeasurable[ℱ t] (u t)) (hρ : ∀ t ω, ‖u t ω‖ ^ 2 ≤ ρ)
    {h : Ω → H} (hm : AEStronglyMeasurable h μ) (hε : ∀ ω, ‖h ω‖ ≤ ε) (n : ℕ) :
    ∑ t ∈ range n, ∫ ω, ⟪h ω, u t ω⟫ * ζ t ω ∂μ ≤ ε * Real.sqrt (n * ρ) := by
  obtain ⟨-, hL, hb⟩ := energyMart_bound hle hmono hζ hζ2 h0 h1 hu hρ n
  have hε0 : 0 ≤ ε := by
    obtain ⟨ω⟩ := Measure.nonempty_of_neZero μ
    exact (norm_nonneg _).trans (hε ω)
  have hint : ∀ t ∈ range n, Integrable (fun ω => ⟪h ω, u t ω⟫ * ζ t ω) μ := by
    intro t _
    refine Integrable.bdd_mul' (c := ε * Real.sqrt ρ) ((hζ2 t).integrable one_le_two)
      (hm.inner ((hu t).mono (hle t)).aestronglyMeasurable) ?_
    refine Filter.Eventually.of_forall fun ω => (norm_inner_le_norm _ _).trans ?_
    exact mul_le_mul (hε ω) (Real.le_sqrt_of_sq_le (hρ t ω)) (norm_nonneg _) hε0
  have hsum : ∀ ω, ∑ t ∈ range n, ⟪h ω, u t ω⟫ * ζ t ω = ⟪h ω, energyMart ζ u n ω⟫ := by
    intro ω
    simp only [energyMart, inner_sum, inner_smul_right]
    exact sum_congr rfl fun t _ => mul_comm _ _
  have hM1 : Integrable (fun ω => ‖energyMart ζ u n ω‖) μ := (hL.integrable one_le_two).norm
  have hM2 : Integrable (fun ω => ‖energyMart ζ u n ω‖ ^ 2) μ := hL.integrable_norm_pow two_ne_zero
  -- the mean of the norm is at most the root of the mean of its square
  have hJ : (∫ ω, ‖energyMart ζ u n ω‖ ∂μ) ^ 2 ≤ n * ρ := by
    set c := ∫ ω, ‖energyMart ζ u n ω‖ ∂μ with hc
    have h2 : 0 ≤ ∫ ω, (‖energyMart ζ u n ω‖ ^ 2 - 2 * c * ‖energyMart ζ u n ω‖ + c ^ 2) ∂μ :=
      integral_nonneg fun ω => by
        have := sq_nonneg (‖energyMart ζ u n ω‖ - c)
        simp only [Pi.zero_apply]
        linarith [this, sub_sq (‖energyMart ζ u n ω‖) c]
    have e1 : ∫ ω, (‖energyMart ζ u n ω‖ ^ 2 - 2 * c * ‖energyMart ζ u n ω‖ + c ^ 2) ∂μ
        = ∫ ω, (‖energyMart ζ u n ω‖ ^ 2 - 2 * c * ‖energyMart ζ u n ω‖) ∂μ + ∫ _ω, c ^ 2 ∂μ :=
      integral_add (hM2.sub (hM1.const_mul _)) (integrable_const _)
    rw [e1, integral_sub hM2 (hM1.const_mul _), integral_const_mul, ← hc, integral_const] at h2
    simp only [measureReal_univ_eq_one, one_smul] at h2
    nlinarith
  rw [← integral_finset_sum _ hint]
  simp only [hsum]
  have hi : Integrable (fun ω => ⟪h ω, energyMart ζ u n ω⟫) μ := by
    simpa only [hsum] using integrable_finset_sum _ hint
  calc ∫ ω, ⟪h ω, energyMart ζ u n ω⟫ ∂μ ≤ ∫ ω, ε * ‖energyMart ζ u n ω‖ ∂μ := by
        refine integral_mono hi (hM1.const_mul _) fun ω => ?_
        exact (real_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_right (hε ω) (norm_nonneg _))
    _ = ε * ∫ ω, ‖energyMart ζ u n ω‖ ∂μ := integral_const_mul _ _
    _ ≤ ε * Real.sqrt (n * ρ) := mul_le_mul_of_nonneg_left (Real.le_sqrt_of_sq_le hJ) hε0

end RoundLaw
