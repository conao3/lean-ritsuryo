module

public import Ritsuryo.Tax.Penalty
meta import Ritsuryo.Basis

/-!
# 加算税の証明（PEN-1、PEN-2）
-/

public section

namespace Ritsuryo.Tax.Penalty

/-- 無申告加算税の第66条第2項と第3項の一致（PEN-1）。実装は第3項の区分の式（加算後累積納付税額の区分ごとの額 −
累積納付税額の区分ごとの額）で計算する。加算後累積納付税額が300万円以下なら、この式は第2項の文言
（納付すべき税額 × 割合 + 50万円を超える部分 × 百分の五）と同じ額になる。300万円を超えても、
区分ごとの額は納付すべき税額について単調に増える。割合は第1項の百分の十五（予知の後）と百分の十（予知の前）。 -/
@[ritsuryo_proof "PEN-1", ritsuryo_basis "国税通則法" "第66条第2項",
  ritsuryo_basis "国税通則法" "第66条第3項"]
theorem pen1_no_return_tiers (rate tax tax' prior : Nat) (hr : rate = 10 ∨ rate = 15) :
    (tax + prior ≤ 3000000 → noReturnCents rate tax prior = noReturnCentsArt2 rate tax prior) ∧
      (tax ≤ tax' → noReturnCents rate tax prior ≤ noReturnCents rate tax' prior) := by
  unfold noReturnCents noReturnCentsArt2 tieredCents
  rcases hr with rfl | rfl <;> constructor <;> intro h <;> omega

/-- 確定額が端数処理前の額の `penaltyFinal` で、端数処理前の額が基礎の半分以下の結果は、PEN-2 の性質を満たす。 -/
theorem finish_props (r : Result) (base : Nat) (hbase : r.base = base)
    (htotal : r.total = penaltyFinal r.totalBeforeRounding)
    (hraw : 2 * r.totalBeforeRounding ≤ r.base) :
    r.base = base ∧ 2 * r.totalBeforeRounding ≤ r.base ∧ r.total ≤ r.totalBeforeRounding ∧
      r.total % 100 = 0 ∧ (r.total = 0 ∨ 5000 ≤ r.total) := by
  refine ⟨hbase, hraw, ?_⟩
  simp only [htotal, penaltyFinal, incidentalFinal, floorTo]
  split <;> omega

/-- 失敗は成功と等しくない。エラーの文面を変数にしておくと、長い文字列リテラルの展開を避けて場合分けを閉じられる。 -/
theorem error_ne_ok {e : String} {r : Result} (h : Except.error e = Except.ok r) : False := by
  cases h

/-- 成功した結果の等しさから、基礎、確定額、端数処理前の額の等しさを取り出す。 -/
theorem ok_fields {q r : Result} (h : (Except.ok q : Except String Result) = Except.ok r) :
    q.base = r.base ∧ q.total = r.total ∧ q.totalBeforeRounding = r.totalBeforeRounding := by
  cases h
  exact ⟨rfl, rfl, rfl⟩

/-- 第66条第3項の区分ごとの額の差は、納付すべき税額に最も高い区分の割合を掛けた額を超えない。 -/
theorem noReturnCents_le (rate tax prior : Nat) (hr : rate = 10 ∨ rate = 15) :
    noReturnCents rate tax prior ≤ tax * 30 := by
  unfold noReturnCents tieredCents
  rcases hr with rfl | rfl <;> omega

/-- 端数処理前の額に現れる項の上限。割合の最大は、重加算税の百分の四十と加重の百分の十の和で百分の五十になる。
`base` は基礎、`excess` は第65条第2項の部分、`prior` は累積納付税額。 -/
theorem raw_bounds (base excess prior : Nat) (h : excess ≤ base) :
    2 * (pct 40 base + pct 10 base) ≤ base ∧ 2 * (pct 10 base + pct 5 excess) ≤ base ∧
      2 * (noReturnCents 15 base prior / 100 + pct 10 base) ≤ base ∧
      2 * (noReturnCents 10 base prior / 100 + pct 10 base) ≤ base ∧
      pct 35 base ≤ pct 40 base ∧ pct 5 base ≤ pct 10 base := by
  have h10 := noReturnCents_le 10 base prior (.inl rfl)
  have h15 := noReturnCents_le 15 base prior (.inr rfl)
  simp only [pct]
  omega

/-- 計算が成功した結果の性質（PEN-2）。基礎は納付すべき税額の一万円未満を切り捨てた額。端数処理前の額は
基礎の半分（最高の割合である重加算税の百分の四十と加重の百分の十の和）を超えない。確定額は端数処理前の額以下の
100 の倍数で、0 か 5,000 円以上になる。証明は種類、時期、重加算税、加重で場合分けする。 -/
@[ritsuryo_proof "PEN-2", ritsuryo_basis "国税通則法" "第65条第1項",
  ritsuryo_basis "国税通則法" "第66条第1項", ritsuryo_basis "国税通則法" "第67条第1項",
  ritsuryo_basis "国税通則法" "第68条第4項", ritsuryo_basis "国税通則法" "第119条第4項"]
theorem pen2_compute (i : Input) : ∀ r, compute i = .ok r →
    r.base = incidentalBase i.tax ∧ 2 * r.totalBeforeRounding ≤ r.base ∧
      r.total ≤ r.totalBeforeRounding ∧ r.total % 100 = 0 ∧ (r.total = 0 ∨ 5000 ≤ r.total) := by
  intro r h
  have hx : incidentalBase (min i.tax (i.tax + i.priorTax - max i.timelyTax 500000)) ≤
      incidentalBase i.tax := floorTo_mono 10000 (Nat.min_le_left _ _)
  suffices hs : r.base = incidentalBase i.tax ∧ r.total = penaltyFinal r.totalBeforeRounding ∧
      2 * r.totalBeforeRounding ≤ r.base from finish_props r _ hs.1 hs.2.1 hs.2.2
  have hb := raw_bounds _ _ (incidentalBase i.priorTax) hx
  simp only [compute, pure, Except.pure, bind, Except.bind, throw, throwThe,
    MonadExceptOf.throw] at h
  repeat' split at h
  all_goals first
    | exact (error_ne_ok h).elim
    | obtain ⟨h1, h2, h3⟩ := ok_fields h
      clear h
      dsimp only at h1 h2 h3
      refine ⟨h1.symm, by rw [← h2, ← h3], ?_⟩
      rw [← h1, ← h3]
      clear h1 h2 h3
      omega

end Ritsuryo.Tax.Penalty
