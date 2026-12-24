module

public import Ritsuryo.Holiday.Article2
public import Ritsuryo.Law
meta import Ritsuryo.Basis

/-!
# 祝日と休日の根拠条文

内閣府 CSV の各行が、どの法令のどの条項による祝日または休日かを決める。行の根拠は次のどれかになる。

- 祝日法第2条の国民の祝日。
- 令和三年の東京大会の特別措置法第32条により、令和2年と令和3年に日付が置き換わった国民の祝日。
- 祝日法第3条第2項の振替休日、同条第3項の国民の休日。
- 1 日または 2 日だけを休日とする特例法の本則（`specialDays`）。

特例法のうち e-Gov 法令検索に収録されているのは
「天皇の即位の日及び即位礼正殿の儀の行われる日を休日とする法律」（`430AC0000000099`）だけで、
ほかの 4 件は衆議院の制定法律の一覧（https://www.shugiin.go.jp/internet/itdb_housei.nsf/html/housei/menu.htm）
の題名と法律番号による。

HOL-C3 は、CSV の特例法による行がすべて `specialDays` にちょうど載っていることと、`basisOf` が挙げる法令が
すべて `Ritsuryo.laws` にあることを検査する。
-/

@[expose] public section

namespace Ritsuryo.Holiday

open Date

/-- 特例法が休日とした日と、その法律の題名。 -/
@[ritsuryo_basis "皇太子明仁親王の結婚の儀の行われる日を休日とする法律" "本則",
  ritsuryo_basis "昭和天皇の大喪の礼の行われる日を休日とする法律" "本則",
  ritsuryo_basis "即位礼正殿の儀の行われる日を休日とする法律" "本則",
  ritsuryo_basis "皇太子徳仁親王の結婚の儀の行われる日を休日とする法律" "本則",
  ritsuryo_basis "天皇の即位の日及び即位礼正殿の儀の行われる日を休日とする法律" "本則"]
def specialDays : List ((Int × Nat × Nat) × String) := [
  ((1959, 4, 10), "皇太子明仁親王の結婚の儀の行われる日を休日とする法律"),
  ((1989, 2, 24), "昭和天皇の大喪の礼の行われる日を休日とする法律"),
  ((1990, 11, 12), "即位礼正殿の儀の行われる日を休日とする法律"),
  ((1993, 6, 9), "皇太子徳仁親王の結婚の儀の行われる日を休日とする法律"),
  ((2019, 5, 1), "天皇の即位の日及び即位礼正殿の儀の行われる日を休日とする法律"),
  ((2019, 10, 22), "天皇の即位の日及び即位礼正殿の儀の行われる日を休日とする法律")]

/-- CSV の行の根拠。 -/
inductive HolidayBasis where
  /-- 祝日法第2条 -/
  | article2
  /-- 東京大会の特別措置法第32条による国民の祝日の日付の特例 -/
  | olympic
  /-- 祝日法第3条第2項の振替休日 -/
  | substitute
  /-- 祝日法第3条第3項の国民の休日 -/
  | citizens
  /-- 題名が `law` の特例法 -/
  | special (law : String)
  deriving DecidableEq, Repr

/-- 根拠の法令名と条項。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条", ritsuryo_basis "国民の祝日に関する法律" "第3条"]
def HolidayBasis.provision : HolidayBasis → String × String
  | .article2 => ("国民の祝日に関する法律", "第2条")
  | .olympic =>
    ("令和三年東京オリンピック競技大会\u30fb東京パラリンピック競技大会特別措置法", "第32条")
  | .substitute => ("国民の祝日に関する法律", "第3条第2項")
  | .citizens => ("国民の祝日に関する法律", "第3条第3項")
  | .special law => (law, "本則")

/-- `y` 年の CSV の行の根拠。「休日」の行は、その日に施行されていた第3条第2項の振替休日に当たるかで、
振替休日と国民の休日に分ける。特例法による行が `specialDays` にないことは HOL-C3 で除いている。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条",
  ritsuryo_basis "国民の祝日に関する法律" "第3条第2項",
  ritsuryo_basis "国民の祝日に関する法律" "第3条第3項"]
def basisOf (y : Int) (e : Entry) : HolidayBasis :=
  match e.kind with
  | .national =>
    let moved := ((olympicOverrides.find? fun o => o.1 == y).map fun o => o.2).getD []
    if moved.contains (e.name, e.month, e.day) then .olympic else .article2
  | .treatedAsNational | .specialLaw =>
    .special ((specialDays.lookup (y, e.month, e.day)).getD "")
  | .rest =>
    let H := fun z => (nationalDaysAround y).contains z
    if isSubstituteAt H (toDays ⟨y, e.month, e.day⟩) then .substitute else .citizens

/-- `y` 年の特例法による行の日付が `specialDays` の `y` 年の日付と一致し、どの行の根拠の法令も
`Ritsuryo.laws` にあるかどうか。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第3条"]
def checkProvisionYear (y : Int) : Bool :=
  let rows := (entriesOf y).filter fun e => e.kind == .specialLaw || e.kind == .treatedAsNational
  (rows.map fun e => (y, e.month, e.day)) ==
      ((specialDays.filter fun d => d.1.1 == y).map fun d => d.1) &&
    (entriesOf y).all fun e => e.kind == .rest || (Law.find? (basisOf y e).provision.1).isSome

end Ritsuryo.Holiday
