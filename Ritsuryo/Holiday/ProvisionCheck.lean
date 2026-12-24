module

public import Ritsuryo.Holiday.Provision
meta import Ritsuryo.Basis

/-!
# HOL-C3 の検査

`checkProvisionYear` を CSV のすべての年について Lean のカーネルで評価する（`decide +kernel`）。
-/

public section

namespace Ritsuryo.Holiday

/-- CSV のすべての年で `checkProvisionYear` が `true` になることをカーネルで直接評価して確かめる。 -/
theorem checkProvisionAll :
    (List.range (Data.lastYear - Data.firstYear + 1).toNat).all
      (fun i => checkProvisionYear (Data.firstYear + i)) = true := by
  decide +kernel

/-- CSV のどの行も、根拠の法令が `Ritsuryo.laws` にある（HOL-C3）。特例法による行の日付は、
`specialDays` のその年の日付とちょうど一致する。「休日」の行の根拠は祝日法第3条なので、場合分けで確かめる。 -/
@[ritsuryo_proof "HOL-C3", ritsuryo_basis "国民の祝日に関する法律" "第2条",
  ritsuryo_basis "国民の祝日に関する法律" "第3条"]
theorem holc3_csv_provisions (y : Int) (h1 : Data.firstYear ≤ y) (h2 : y ≤ Data.lastYear) :
    ((entriesOf y).filter fun e => e.kind == .specialLaw || e.kind == .treatedAsNational).map
        (fun e => (y, e.month, e.day)) =
      (specialDays.filter fun d => d.1.1 == y).map (fun d => d.1) ∧
    ∀ e ∈ entriesOf y, (Law.find? (basisOf y e).provision.1).isSome = true := by
  have hc : checkProvisionYear y = true := by
    have := checkProvisionAll
    rw [List.all_eq_true] at this
    have := this (y - Data.firstYear).toNat (by rw [List.mem_range]; omega)
    rwa [show Data.firstYear + (((y - Data.firstYear).toNat : Nat) : Int) = y by omega] at this
  simp only [checkProvisionYear, Bool.and_eq_true, List.all_eq_true, beq_iff_eq,
    Bool.or_eq_true] at hc
  obtain ⟨hdates, hlaws⟩ := hc
  refine ⟨by simpa using hdates, fun e he => ?_⟩
  rcases hlaws e he with hrest | h
  · simp only [basisOf, hrest]
    split <;> decide +kernel
  · exact h

end Ritsuryo.Holiday
