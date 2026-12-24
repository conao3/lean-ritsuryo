module

public import Ritsuryo.Tax.Inheritance
meta import Ritsuryo.Basis

/-!
# 相続税の証明（TAX-2、INH-1〜INH-3）
-/

public section

namespace Ritsuryo.Tax.Inheritance

/-- 速算表の税額は、取得金額が 200 円の倍数なら百分の一円単位で 100 の倍数（円で割り切れる）になる。 -/
theorem quickCents_dvd (x : Nat) (h : x % 200 = 0) : quickCents x % 100 = 0 := by
  unfold quickCents
  repeat' split
  all_goals omega

/-- 速算表の式と第16条の区分ごとの積み上げが、すべての取得金額で一致する。千円の倍数の取得金額では、
実装の `taxOn`（円）は積み上げの額を円にしたものと等しい。 -/
@[ritsuryo_proof "TAX-2", ritsuryo_basis "相続税法" "第16条"]
theorem tax2_quick_eq_spec (x : Nat) :
    quickCents x = taxCentsSpec x ∧ (x % 1000 = 0 → 100 * taxOn x = taxCentsSpec x) := by
  have hq : quickCents x = taxCentsSpec x := (congrFun taxCentsSpec_eq_quickCents x).symm
  refine ⟨hq, fun h => ?_⟩
  have := quickCents_dvd x (by omega)
  rw [← hq]
  simp only [taxOn, taxCentsSpec_eq_quickCents]
  omega

/-- 順位の人数が正であること（`rankOf` の結果はいつもこれを満たす）。 -/
@[ritsuryo_basis "民法" "第889条第1項"]
def Rank.Valid : Rank → Prop
  | .children n => 0 < n
  | .ascendants n => 0 < n
  | .siblings f s => 0 < f + s
  | .none => True

/-- `rankOf` が返す血族相続人の順位は常に `Rank.Valid`（人数が正）を満たす。 -/
theorem rankOf_valid (h : Heirs) : (rankOf h).Valid := by
  simp only [rankOf]
  repeat' split
  all_goals simp_all [Rank.Valid]

/-- 各要素の重みに定数 `g` を掛けてから足した合計は、重みの合計に `g` を掛けたものに等しい。 -/
theorem sum_map_mul (g : Nat) (xs : List (HeirKind × Nat)) :
    ((xs.map fun (k, w) => (k, g * w)).map (·.2)).sum = g * (xs.map (·.2)).sum := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.map_cons, List.sum_cons] at *
    rw [ih, Nat.mul_add]

/-- 法定相続分の性質を、順位ごとに場合分けして示す。 -/
theorem shares_props (spouse : Bool) (r : Rank) (hv : r.Valid)
    (hsome : spouse = true ∨ r ≠ .none) :
    let sh := statutoryShares spouse r
    (sh.shares.map (·.2)).sum = sh.denominator ∧ 0 < sh.denominator ∧
      (∀ p ∈ sh.shares, 0 < p.2) ∧
      (∀ a b, (HeirKind.fullSibling, a) ∈ sh.shares → (HeirKind.halfSibling, b) ∈ sh.shares →
        a = 2 * b) := by
  cases r <;> cases spouse <;> simp at hsome <;>
    simp [Rank.Valid, statutoryShares, groupShares, members, totalWeight, List.sum_replicate_nat,
      List.mem_replicate] at hv ⊢ <;>
    first
      | omega
      | (refine ⟨?_, ?_⟩ <;> intros <;> simp_all <;> omega)
      | (refine ⟨?_, ?_, ?_⟩ <;> intros <;> simp_all <;> omega)
      | (refine ⟨by omega, by omega, ⟨by omega, ?_⟩, by omega⟩
         intro _ _ h
         rcases h with ⟨-, -, rfl⟩ | ⟨-, -, rfl⟩ <;> omega)

/-- 法定相続分（INH-1）。相続人がいれば、各自の相続分は正で、合計はちょうど 1（分子の合計が分母に等しい）。
半血の兄弟姉妹の相続分は全血の兄弟姉妹の二分の一。 -/
@[ritsuryo_proof "INH-1", ritsuryo_basis "民法" "第900条"]
theorem inh1_statutory_shares (h : Heirs) (hsome : h.spouse = true ∨ rankOf h ≠ .none) :
    let sh := statutoryShares h.spouse (rankOf h)
    (sh.shares.map (·.2)).sum = sh.denominator ∧ 0 < sh.denominator ∧
      (∀ p ∈ sh.shares, 0 < p.2) ∧
      (∀ a b, (HeirKind.fullSibling, a) ∈ sh.shares → (HeirKind.halfSibling, b) ∈ sh.shares →
        a = 2 * b) :=
  shares_props h.spouse (rankOf h) (rankOf_valid h) hsome

/-- 取得金額に対する税額は、取得金額について単調。 -/
theorem taxOn_mono {x y : Nat} (h : x ≤ y) : taxOn x ≤ taxOn y := by
  have hq : quickCents x ≤ quickCents y := by
    unfold quickCents
    repeat' split
    all_goals omega
  simp only [taxOn, taxCentsSpec_eq_quickCents]
  exact Nat.div_le_div_right hq

/-- 項ごとに大小が決まっている和は、和の大小も同じになる。 -/
theorem sum_map_le {α : Type} (xs : List α) (f g : α → Nat) (h : ∀ x, f x ≤ g x) :
    (xs.map f).sum ≤ (xs.map g).sum := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have := h x
    simp only [List.map_cons, List.sum_cons]
    omega

/-- 相続分で按分して千円未満を切り捨てた額に分母を掛けた合計は、按分する額に分子の合計を掛けた額を超えない。 -/
theorem sum_acquired_le (estate d : Nat) (xs : List (HeirKind × Nat)) :
    (xs.map fun x => floorTo 1000 (estate * x.2 / d)).sum * d ≤
      estate * (xs.map (·.2)).sum := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    have h1 : floorTo 1000 (estate * x.2 / d) * d ≤ estate * x.2 :=
      Nat.le_trans (Nat.mul_le_mul_right d (floorTo_le 1000 _)) (Nat.div_mul_le_self _ _)
    simp only [List.map_cons, List.sum_cons, Nat.add_mul, Nat.mul_add]
    omega

/-- 相続税の総額の端数処理前の額。`compute` の `totalBeforeRounding` を、課税遺産総額 `estate` と
法定相続分 `sh` の式で書いたもの。 -/
theorem totalBeforeRounding_eq (v : Nat) (h : Heirs) :
    (compute v h).totalBeforeRounding =
      if (statutoryShares h.spouse (rankOf h)).shares.isEmpty
      then taxOn (floorTo 1000 (v - basicDeduction h))
      else ((statutoryShares h.spouse (rankOf h)).shares.map fun x => taxOn (floorTo 1000
        ((v - basicDeduction h) * x.2 /
          (statutoryShares h.spouse (rankOf h)).denominator))).sum := by
  simp only [compute, List.map_map, Function.comp_def]

/-- 相続税の総額は、課税価格の合計額について単調。 -/
theorem total_mono (h : Heirs) {v v' : Nat} (hv : v ≤ v') :
    (compute v h).total ≤ (compute v' h).total := by
  have hf (w : Nat) : (compute w h).total = floorTo 100 (compute w h).totalBeforeRounding := by
    simp only [compute]
  rw [hf, hf, totalBeforeRounding_eq, totalBeforeRounding_eq]
  have he : v - basicDeduction h ≤ v' - basicDeduction h := Nat.sub_le_sub_right hv _
  generalize v - basicDeduction h = e at *
  generalize v' - basicDeduction h = e' at *
  apply floorTo_mono 100
  split
  · exact taxOn_mono (floorTo_mono 1000 he)
  · exact sum_map_le _ _ _ fun x => taxOn_mono (floorTo_mono 1000
      (Nat.div_le_div_right (Nat.mul_le_mul_right _ he)))

/-- 課税価格の合計額が基礎控除額以下なら、相続税の総額は 0。 -/
theorem total_eq_zero (h : Heirs) {v : Nat} (hv : v ≤ basicDeduction h) :
    (compute v h).total = 0 := by
  have h0 : v - basicDeduction h = 0 := Nat.sub_eq_zero_of_le hv
  have hz : taxOn 0 = 0 := by simp [taxOn, taxCentsSpec_eq_quickCents, quickCents]
  have hs (xs : List (HeirKind × Nat)) : (xs.map fun _ => 0).sum = 0 := by
    induction xs with
    | nil => rfl
    | cons x xs ih => simpa using ih
  simp only [compute, h0, Nat.zero_mul, Nat.zero_div, floorTo, hz, List.map_map,
    Function.comp_def, hs]
  split <;> rfl

/-- 相続人の取得金額の合計は、課税遺産総額を超えない。相続分の分子の合計が分母に等しい（INH-1）ことによる。 -/
theorem acquired_le (v : Nat) (h : Heirs) :
    ((compute v h).heirs.map (·.acquired)).sum ≤ v - basicDeduction h := by
  by_cases hsome : h.spouse = true ∨ rankOf h ≠ .none
  · have hp := inh1_statutory_shares h hsome
    have hle := sum_acquired_le (v - basicDeduction h)
      (statutoryShares h.spouse (rankOf h)).denominator
      (statutoryShares h.spouse (rankOf h)).shares
    rw [hp.1] at hle
    simp only [compute, List.map_map, Function.comp_def]
    exact Nat.le_of_mul_le_mul_right hle hp.2.1
  · simp only [not_or, Bool.not_eq_true, ne_eq, Decidable.not_not] at hsome
    simp [compute, hsome.1, hsome.2, statutoryShares, groupShares, members]

/-- 相続税の総額の計算全体の性質（INH-2）。課税遺産総額は課税価格の合計額から基礎控除額を引いた額で、
基礎控除額以下なら総額は 0。相続人の取得金額の合計は課税遺産総額を超えない。総額は端数処理前の合計を
超えない最大の 100 の倍数で、課税価格の合計額について単調。 -/
@[ritsuryo_proof "INH-2", ritsuryo_basis "相続税法" "第15条第1項",
  ritsuryo_basis "相続税法" "第16条"]
theorem inh2_compute (value : Nat) (h : Heirs) :
    let r := compute value h
    r.taxableEstate = value - basicDeduction h ∧
      (value ≤ basicDeduction h → r.total = 0) ∧
      (r.heirs.map (·.acquired)).sum ≤ r.taxableEstate ∧
      r.total ≤ r.totalBeforeRounding ∧ r.totalBeforeRounding < r.total + 100 ∧
      r.total % 100 = 0 ∧
      ∀ value', value ≤ value' → r.total ≤ (compute value' h).total := by
  have ht : (compute value h).total = floorTo 100 (compute value h).totalBeforeRounding := by
    simp only [compute]
  have hr := rnd1_floorTo 100 (by decide) (compute value h).totalBeforeRounding 0
  have he : (compute value h).taxableEstate = value - basicDeduction h := by simp only [compute]
  refine ⟨he, total_eq_zero h, he ▸ acquired_le value h, ?_, ?_, ?_, fun _ hv => total_mono h hv⟩
  · rw [ht]
    exact hr.1
  · rw [ht]
    omega
  · rw [ht]
    exact Nat.mod_eq_zero_of_dvd hr.2.2.1

/-- 人数の上限の働き（INH-3）。`computeChecked` は、人数の合計が `maxHeirs` 以下のとき `compute` と同じ結果を返し、
そのとき相続人の並びは `maxHeirs` を超えない。上限を超えるときは結果を返さない。 -/
@[ritsuryo_proof "INH-3", ritsuryo_basis "相続税法" "第16条"]
theorem inh3_heir_limit (value : Nat) (h : Heirs) :
    (h.total ≤ maxHeirs → computeChecked value h = .ok (compute value h) ∧
      (compute value h).heirs.length ≤ maxHeirs) ∧
      (maxHeirs < h.total → ∀ r, computeChecked value h ≠ .ok r) := by
  have hlen : (compute value h).heirs.length ≤ h.total := by
    simp only [compute, statutoryShares, List.length_map, List.length_append, Heirs.total, rankOf,
      countedAdopted]
    repeat' split
    all_goals simp [members] <;> omega
  refine ⟨fun hle => ⟨?_, Nat.le_trans hlen hle⟩, fun hgt r => ?_⟩
  · simp [computeChecked, checkHeirs, hle, Except.map]
  · have : ¬ h.total ≤ maxHeirs := by omega
    simp [computeChecked, checkHeirs, this, Except.map]

end Ritsuryo.Tax.Inheritance
