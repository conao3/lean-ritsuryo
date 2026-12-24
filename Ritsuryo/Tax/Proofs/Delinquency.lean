module

public import Ritsuryo.Tax.Delinquency
meta import Ritsuryo.Basis

/-!
# 延滞税と利子税の証明（DEL-1〜DEL-4）
-/

public section

namespace Ritsuryo.Tax.Delinquency

/-- 延滞税・利子税の割合の特例は本則を超えない（DEL-1）。どの特例基準割合でも、2月以内の割合は年7.3%以下、
その後の割合は年14.6%以下で、2月以内の割合はその後の割合以下。利子税の割合も年7.3%以下。 -/
@[ritsuryo_proof "DEL-1", ritsuryo_basis "国税通則法" "第60条第2項",
  ritsuryo_basis "租税特別措置法" "第94条第1項", ritsuryo_basis "租税特別措置法" "第93条第1項"]
theorem del1_special_rates_le (s : Nat) (y : Int) :
    lowerRate s ≤ 73 ∧ higherRate s ≤ 146 ∧ lowerRate s ≤ higherRate s ∧ interestRate y s ≤ 73 := by
  simp only [lowerRate, higherRate, interestRate]
  refine ⟨?_, ?_, ?_, ?_⟩ <;> repeat' split
  all_goals omega

/-- 区間の並びの額（端数処理前、365,000 分の一円単位）。 -/
@[ritsuryo_basis "租税特別措置法" "第96条第2項"]
def segmentsRaw (base : Nat) (segs : List Segment) : Nat :=
  (segs.map fun s => base * s.rate * s.days).sum

/-- 区間の並びに 1 日分を足すと、端数処理前の合計額にその日の `基礎税額 × 割合` が加わる。 -/
theorem segmentsRaw_addDay (base : Nat) (segs : List Segment) (z : Int) (b : Bool) (r : Nat) :
    segmentsRaw base (addDay segs z b r) = segmentsRaw base segs + base * r := by
  unfold addDay
  split
  · rename_i s rest
    split
    · rename_i h
      simp only [Bool.and_eq_true, beq_iff_eq] at h
      obtain ⟨-, hr⟩ := h
      simp only [segmentsRaw, List.map_cons, List.sum_cons, hr, Nat.mul_succ]
      omega
    · simp only [segmentsRaw, List.map_cons, List.sum_cons, Nat.mul_one]
      omega
  · simp [segmentsRaw]

/-- `n` 日分を順に `addDay` で畳み込んだ端数処理前の合計額は、元の合計額に `rawSpec` を足したものと等しい。 -/
theorem segmentsRaw_foldl (base : Nat) (bandAt : Int → Bool) (rateAt : Int → Nat) (start : Int)
    (n : Nat) (acc : List Segment) :
    segmentsRaw base ((List.range n).foldl
      (fun acc (i : Nat) => addDay acc (start + i) (bandAt (start + i)) (rateAt (start + i))) acc) =
      segmentsRaw base acc + rawSpec base rateAt start n := by
  induction n with
  | zero => simp [rawSpec]
  | succ n ih =>
    rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil, segmentsRaw_addDay, ih]
    simp only [rawSpec, List.range_succ, List.map_append, List.sum_append, List.map_cons,
      List.map_nil, List.sum_cons, List.sum_nil]
    omega

/-- 延滞税の端数処理前の額の性質（DEL-2）。
日ごとの合計（仕様）は期間を前後に分けると前と後の和になり（加法性）、税額と日数について単調。
区間に分けた計算の端数処理前の額は、日ごとの合計と一致する。 -/
@[ritsuryo_proof "DEL-2", ritsuryo_basis "国税通則法" "第60条第2項",
  ritsuryo_basis "利率等の表示の年利建て移行に関する法律" "第25条"]
theorem del2_additive_monotone (base base' : Nat) (rateAt : Int → Nat) (bandAt : Int → Bool)
    (start : Int) (n m : Nat) :
    rawSpec base rateAt start (n + m) =
        rawSpec base rateAt start n + rawSpec base rateAt (start + n) m ∧
      (base ≤ base' → rawSpec base rateAt start n ≤ rawSpec base' rateAt start n) ∧
      rawSpec base rateAt start n ≤ rawSpec base rateAt start (n + m) ∧
      segmentsRaw base (segments bandAt rateAt start n) = rawSpec base rateAt start n := by
  have hadd : rawSpec base rateAt start (n + m) =
      rawSpec base rateAt start n + rawSpec base rateAt (start + n) m := by
    simp only [rawSpec, List.range_add, List.map_append, List.sum_append, List.map_map]
    congr 2
    apply List.map_congr_left
    intro i _
    simp only [Function.comp_apply]
    congr 2
    push_cast
    omega
  refine ⟨hadd, fun h => ?_, by omega, ?_⟩
  · simp only [rawSpec]
    induction (List.range n) with
    | nil => simp
    | cons i is ih =>
      simp only [List.map_cons, List.sum_cons]
      have := Nat.mul_le_mul_right (rateAt (start + i)) h
      omega
  · simp only [segments, segmentsRaw, List.map_reverse, List.sum_reverse_nat]
    have := segmentsRaw_foldl base bandAt rateAt start n []
    simpa [segmentsRaw] using this

/-- 法定納期限以前の納付では延滞税が生じない（DEL-3）。
計算の初日は法定納期限の翌日。日数の差が 0 日に切り詰められるため、割合の区間は空になり延滞税額も 0 円になる。 -/
@[ritsuryo_proof "DEL-3", ritsuryo_basis "国税通則法" "第60条第2項"]
theorem del3_no_accrual_by_legal_due_date (rates : Int → Nat) (tax : Nat)
    (legalDueDate dueDate paymentDate : Date) (h : paymentDate.toDays ≤ legalDueDate.toDays) :
    let result := delinquencyTax rates tax legalDueDate dueDate paymentDate
    result.start = legalDueDate.toDays + 1 ∧ result.days = 0 ∧ result.segments = [] ∧
      result.total = 0 := by
  have hdays : (paymentDate.toDays - legalDueDate.toDays).toNat = 0 := by omega
  simp [delinquencyTax, hdays, computeWith, segments, interestFinal, incidentalFinal]

/-- 区間ごとに一円未満を切り捨てた額の合計は、端数処理前の額を超えない。 -/
theorem sum_segmentAmount_le (base : Nat) (segs : List Segment) :
    365000 * (segs.map (segmentAmount base)).sum ≤ segmentsRaw base segs := by
  induction segs with
  | nil => simp [segmentsRaw]
  | cons s rest ih =>
    simp only [segmentsRaw, List.map_cons, List.sum_cons, segmentAmount] at *
    omega

/-- どの日の割合も `cap` 以下なら、日ごとの合計は `税額 × cap × 日数` を超えない。 -/
theorem rawSpec_le (base cap : Nat) (rateAt : Int → Nat) (hcap : ∀ z, rateAt z ≤ cap) (start : Int)
    (n : Nat) : rawSpec base rateAt start n ≤ base * cap * n := by
  induction n with
  | zero => simp [rawSpec]
  | succ n ih =>
    have h := Nat.mul_le_mul_left base (hcap (start + n))
    simp only [rawSpec, List.range_succ, List.map_append, List.sum_append, List.map_cons,
      List.map_nil, List.sum_cons, List.sum_nil, Nat.mul_succ] at *
    omega

/-- 利子税の計算全体の性質（DEL-4）。基礎は税額の一万円未満を切り捨てた額、計算の初日は
`fromDate` の翌日、日数は `fromDate` から `toDate` までの日数で、`toDate` が `fromDate` 以前なら税額は 0 になる。
端数処理前の額は年7.3%で日割りした額を超えず、確定額はそれ以下の 100 の倍数で、0 か 1,000 円以上になる。 -/
@[ritsuryo_proof "DEL-4", ritsuryo_basis "租税特別措置法" "第93条第1項",
  ritsuryo_basis "租税特別措置法" "第96条第2項", ritsuryo_basis "国税通則法" "第118条第3項",
  ritsuryo_basis "国税通則法" "第119条第4項"]
theorem del4_interest_tax (rates : Int → Nat) (tax : Nat) (fromDate toDate : Date) :
    let r := interestTax rates tax fromDate toDate
    r.base = incidentalBase tax ∧ r.start = fromDate.toDays + 1 ∧
      r.days = (toDate.toDays - fromDate.toDays).toNat ∧
      (toDate.toDays ≤ fromDate.toDays → r.total = 0) ∧
      365000 * r.totalBeforeRounding ≤ r.base * 73 * r.days ∧
      r.total ≤ r.totalBeforeRounding ∧ r.total % 100 = 0 ∧ (r.total = 0 ∨ 1000 ≤ r.total) := by
  refine ⟨rfl, rfl, rfl, fun h => ?_, ?_, ?_⟩
  · have hdays : (toDate.toDays - fromDate.toDays).toNat = 0 := by omega
    simp [interestTax, hdays, computeWith, segments, interestFinal, incidentalFinal]
  · let rateAt := fun z : Int => interestRate (Date.ofDays z).year (rates (Date.ofDays z).year)
    let n := (toDate.toDays - fromDate.toDays).toNat
    have h1 := sum_segmentAmount_le (incidentalBase tax)
      (segments (fun _ => false) rateAt (fromDate.toDays + 1) n)
    have h2 := (del2_additive_monotone (incidentalBase tax) 0 rateAt (fun _ => false)
      (fromDate.toDays + 1) n 0).2.2.2
    have h3 := rawSpec_le (incidentalBase tax) 73 rateAt
      (fun z => (del1_special_rates_le _ (Date.ofDays z).year).2.2.2) (fromDate.toDays + 1) n
    rw [h2] at h1
    exact Nat.le_trans h1 h3
  · simp only [interestTax, computeWith, interestFinal, incidentalFinal, floorTo]
    split <;> omega

end Ritsuryo.Tax.Delinquency
