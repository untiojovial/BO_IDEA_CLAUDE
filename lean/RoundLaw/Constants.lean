import Mathlib

/-!
# The constants in the proof of Theorem 4(a)
-/

namespace RoundLaw

open Real

/-- The noise left in the `t`th centred reading: `m = M - t + 1` readings are not yet seen. -/
theorem residual_noise {M t : ℝ} (hM : 0 < M) (h : t < M + 1) :
    (1 - 1 / M) - (t - 1) * ((1 / M) * (1 / (M - t + 1))) = 1 - 1 / (M - t + 1) := by
  have : M - t + 1 ≠ 0 := by linarith
  field_simp; ring

/-- The signal in a normalized innovation: `a = ‖r'‖²`, `b = ‖r''‖²`, `v = ν²`, `d = D²`, `s = τ²`. -/
theorem signal_bound {a b v d s : ℝ} (hd : 0 < d) (hs : 0 ≤ s) (ha : 0 ≤ a) (hb : v ≤ b)
    (hab : a + b ≤ 4 * d + v) (hv : s / 2 ≤ v) : a / (a + b) ≤ 8 * d / (d + s) := by
  rcases (add_nonneg ha ((by positivity : 0 ≤ s / 2).trans (hv.trans hb))).eq_or_lt with h | h
  · rw [← h]; simp; positivity
  · rw [div_le_div_iff₀ h (by linarith)]
    have h1 : a ≤ 4 * d := by linarith
    have h2 : s / 2 ≤ b := hv.trans hb
    nlinarith [mul_nonneg ha hd.le, mul_nonneg hs ha, mul_le_mul_of_nonneg_left h2 hd.le,
      mul_le_mul_of_nonneg_right h1 hs]

/-- The discount never exceeds four times `κ` when the variances are at most one, that is, `D ≤ 2`. -/
theorem kappa_bound {k d s : ℝ} (hk : 0 ≤ k) (hd : 0 < d) (hd4 : d ≤ 4) (hs : 0 ≤ s) :
    k * d / (d + s) ≤ 4 * (k / (1 + s)) := by
  rw [← mul_div_assoc, div_le_div_iff₀ (by linarith) (by linarith)]
  nlinarith [mul_nonneg hk hd.le, mul_nonneg hk hs, mul_nonneg (mul_nonneg hk hs) (sub_nonneg.mpr hd4)]

/-- The last step: the energy bound `D √(8 κ_D)` against the two-point bound on `B`. -/
theorem energy_vs_two_points {k D s B : ℝ} (hk : 0 < k) (hD : 0 < D) (hs : 0 ≤ s)
    (hB : D ^ 2 / √(2 * π * (D ^ 2 + 6 * s / k)) ≤ B) :
    D * √(8 * (k * D ^ 2 / (D ^ 2 + s))) ≤ B * √(16 * π * (k * D ^ 2 / (D ^ 2 + s) + 6)) := by
  have hD2 : 0 < D ^ 2 := by positivity
  have hX : 0 < 2 * π * (D ^ 2 + 6 * s / k) := by positivity
  refine le_trans ?_ (mul_le_mul_of_nonneg_right hB (sqrt_nonneg _))
  rw [div_mul_eq_mul_div, le_div_iff₀ (sqrt_pos.mpr hX)]
  have key : √(8 * (k * D ^ 2 / (D ^ 2 + s))) * √(2 * π * (D ^ 2 + 6 * s / k))
      ≤ D * √(16 * π * (k * D ^ 2 / (D ^ 2 + s) + 6)) := by
    rw [← sqrt_mul (by positivity)]
    refine sqrt_le_iff.mpr ⟨by positivity, ?_⟩
    rw [mul_pow, sq_sqrt (by positivity)]
    have e : D ^ 2 * (16 * π * (k * D ^ 2 / (D ^ 2 + s) + 6))
        - 8 * (k * D ^ 2 / (D ^ 2 + s)) * (2 * π * (D ^ 2 + 6 * s / k))
        = 96 * π * D ^ 2 * (D ^ 2 / (D ^ 2 + s)) := by
      have : D ^ 2 + s ≠ 0 := by positivity
      field_simp; ring
    have : 0 ≤ 96 * π * D ^ 2 * (D ^ 2 / (D ^ 2 + s)) := by positivity
    linarith
  calc _ = D * (√(8 * (k * D ^ 2 / (D ^ 2 + s))) * √(2 * π * (D ^ 2 + 6 * s / k))) := by ring
    _ ≤ D * (D * √(16 * π * (k * D ^ 2 / (D ^ 2 + s) + 6))) := mul_le_mul_of_nonneg_left key hD.le
    _ = _ := by ring

end RoundLaw
