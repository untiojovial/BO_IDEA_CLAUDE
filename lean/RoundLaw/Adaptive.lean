import Mathlib

/-!
# From fixed designs to adaptive designs (the step of Lemma 1 of the paper)

`S` is the finite set of designs. For a fixed design `s`, `past s` is everything seen before the current
round, private randomness included, and `e s` is the innovation of the current round. An adaptive policy
uses the design `σ ω`, and the event `σ = s` is decided by `past s`. If for every fixed design the
innovation has law `ν` and is independent of the past, the same holds for the adaptive one.
-/

open MeasureTheory ProbabilityTheory

namespace RoundLaw

variable {Ω S β X : Type*} [Fintype S] [MeasurableSpace Ω] [MeasurableSpace β] [MeasurableSpace X]
  {μ : Measure Ω} [IsProbabilityMeasure μ] {ν : Measure X} [IsProbabilityMeasure ν]

lemma measurable_glue {γ : Type*} [MeasurableSpace γ] (g : S → Ω → γ) (σ : Ω → S)
    (hσ : ∀ s, MeasurableSet (σ ⁻¹' {s})) (hg : ∀ s, Measurable (g s)) :
    Measurable fun ω => g (σ ω) ω := by
  intro C hC
  have : (fun ω => g (σ ω) ω) ⁻¹' C = ⋃ s, (σ ⁻¹' {s} ∩ g s ⁻¹' C) := by ext ω; simp
  rw [this]
  exact MeasurableSet.iUnion fun s => (hσ s).inter (hg s hC)

/-- **Adaptive innovations.** The past and the innovation of an adaptive policy have the joint law
`law(past) ⊗ ν`. -/
theorem adaptive_innovation (past : S → Ω → β) (e : S → Ω → X) (σ : Ω → S)
    (hp : ∀ s, Measurable (past s)) (he : ∀ s, Measurable (e s))
    (hσ : ∀ s, ∃ B, MeasurableSet B ∧ σ ⁻¹' {s} = past s ⁻¹' B)
    (hind : ∀ s, IndepFun (past s) (e s) μ) (hlaw : ∀ s, μ.map (e s) = ν) :
    μ.map (fun ω => (past (σ ω) ω, e (σ ω) ω)) = (μ.map fun ω => past (σ ω) ω).prod ν := by
  classical
  choose B hB hσB using hσ
  have hσm : ∀ s, MeasurableSet (σ ⁻¹' {s}) := fun s => by rw [hσB s]; exact hp s (hB s)
  have hP := measurable_glue past σ hσm hp
  have hE := measurable_glue e σ hσm he
  haveI : IsProbabilityMeasure (μ.map fun ω => past (σ ω) ω) := isProbabilityMeasure_map hP.aemeasurable
  symm
  refine Measure.prod_eq fun A C hA hC => ?_
  rw [Measure.map_apply (hP.prodMk hE) (hA.prod hC), Measure.map_apply hP hA]
  have split : ∀ D : Set Ω, MeasurableSet D → μ D = ∑ s, μ (σ ⁻¹' {s} ∩ D) := by
    intro D hD
    have hD' : D = ⋃ s, (σ ⁻¹' {s} ∩ D) := by ext ω; simp
    conv_lhs => rw [hD']
    rw [measure_iUnion, tsum_fintype]
    · intro s t hst
      refine Set.disjoint_left.mpr fun ω h1 h2 => hst ?_
      exact h1.1.symm.trans h2.1
    · exact fun s => (hσm s).inter hD
  rw [split _ ((hP.prodMk hE) (hA.prod hC)), split _ (hP hA), Finset.sum_mul]
  refine Finset.sum_congr rfl fun s _ => ?_
  have h1 : σ ⁻¹' {s} ∩ (fun ω => (past (σ ω) ω, e (σ ω) ω)) ⁻¹' A ×ˢ C
      = past s ⁻¹' (B s ∩ A) ∩ e s ⁻¹' C := by
    ext ω
    have := Set.ext_iff.mp (hσB s) ω
    simp only [Set.mem_inter_iff, Set.mem_preimage, Set.mem_singleton_iff, Set.mem_prod] at this ⊢
    constructor
    · rintro ⟨h, ha, hc⟩; subst h; exact ⟨⟨this.mp rfl, ha⟩, hc⟩
    · rintro ⟨⟨hb, ha⟩, hc⟩; have h := this.mpr hb; subst h; exact ⟨rfl, ha, hc⟩
  have h2 : σ ⁻¹' {s} ∩ (fun ω => past (σ ω) ω) ⁻¹' A = past s ⁻¹' (B s ∩ A) := by
    ext ω
    have := Set.ext_iff.mp (hσB s) ω
    simp only [Set.mem_inter_iff, Set.mem_preimage, Set.mem_singleton_iff] at this ⊢
    constructor
    · rintro ⟨h, ha⟩; subst h; exact ⟨this.mp rfl, ha⟩
    · rintro ⟨hb, ha⟩; have h := this.mpr hb; subst h; exact ⟨rfl, ha⟩
  rw [h1, h2, (hind s).measure_inter_preimage_eq_mul _ _ ((hB s).inter hA) hC,
    ← Measure.map_apply (he s) hC, hlaw s]

/-- In particular the innovation has law `ν` and is independent of the past. -/
theorem adaptive_innovation_indep (past : S → Ω → β) (e : S → Ω → X) (σ : Ω → S)
    (hp : ∀ s, Measurable (past s)) (he : ∀ s, Measurable (e s))
    (hσ : ∀ s, ∃ B, MeasurableSet B ∧ σ ⁻¹' {s} = past s ⁻¹' B)
    (hind : ∀ s, IndepFun (past s) (e s) μ) (hlaw : ∀ s, μ.map (e s) = ν) :
    μ.map (fun ω => e (σ ω) ω) = ν ∧ IndepFun (fun ω => past (σ ω) ω) (fun ω => e (σ ω) ω) μ := by
  have h := adaptive_innovation past e σ hp he hσ hind hlaw
  have hσm : ∀ s, MeasurableSet (σ ⁻¹' {s}) := fun s => by
    obtain ⟨B, hB, h⟩ := hσ s; rw [h]; exact hp s hB
  have hP := measurable_glue past σ hσm hp
  have hE := measurable_glue e σ hσm he
  haveI : IsProbabilityMeasure (μ.map fun ω => past (σ ω) ω) := isProbabilityMeasure_map hP.aemeasurable
  have h2 : μ.map (fun ω => e (σ ω) ω) = ν := by
    have : μ.map (fun ω => e (σ ω) ω) = (μ.map fun ω => (past (σ ω) ω, e (σ ω) ω)).map Prod.snd := by
      rw [Measure.map_map measurable_snd (hP.prodMk hE)]; rfl
    rw [this, h, Measure.map_snd_prod]; simp
  exact ⟨h2, (indepFun_iff_map_prod_eq_prod_map_map hP.aemeasurable hE.aemeasurable).mpr (by rw [h, h2])⟩

end RoundLaw
