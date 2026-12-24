module

public import Ritsuryo.Cli.Commands
public import Tests.Harness

/-!
# CLI と JSON の境界テスト

`Args.nat?` の負数判定、`Json.parse` の入れ子深さ制限、`checkValue` の字句および空配列検査、
`Subcommand.run` の未知列挙値の拒否を単体で確かめる。
-/

public section

namespace Ritsuryo.Tests.Cli

open Ritsuryo.Cli

/-- `n` 重にネストした JSON 配列文字列 `[[...]]` を作る。 -/
def nestedBrackets (n : Nat) : String :=
  "".pushn '[' n ++ "".pushn ']' n

/-- CLI 層と JSON 構文解析の境界条件を確かめる。 -/
def boundaries : TestM Unit := do
  let args : Args := ⟨#[("Neg", .num (-5)), ("Zero", .num 0), ("Pos", .num 42)]⟩
  checkEq "負の JSON 整数に対する Args.nat? は none" (args.nat? "Neg") none
  checkEq "0 に対する Args.nat? は some 0" (args.nat? "Zero") (some 0)
  checkEq "正の整数に対する Args.nat? は some 42" (args.nat? "Pos") (some 42)
  check "深さ 64 段の JSON 配列は受理する" (Json.parse (nestedBrackets 64)).isOk
  check "深さ 65 段の JSON 配列は深さ上限で拒否する" !(Json.parse (nestedBrackets 65)).isOk
  check "深さ 100 段の JSON 配列は深さ上限で拒否する" !(Json.parse (nestedBrackets 100)).isOk
  let natParam : Param := { name := "tax", type := .nat, help := "税額" }
  check "アンダースコア区切りの数字を拒否する" !(checkValue natParam (.str "1_000")).isOk
  check "先頭プラス記号を拒否する" !(checkValue natParam (.str "+5")).isOk
  check "全角数字を拒否する" !(checkValue natParam (.str "１２３")).isOk
  let listParam : Param :=
    { name := "holiday-classes", type := .enumList ["sunday", "saturday"], help := "休日区分" }
  check "空の enumList 配列を拒否する" !(checkValue listParam (.arr #[])).isOk
  let dedupActual := match checkValue listParam
      (.arr #[.str "saturday", .str "sunday", .str "saturday"]) with
    | .ok (.arr xs) => xs.toList.filterMap fun | .str s => some s | _ => none
    | _ => []
  checkEq "enumList の重複は順序を保って除去する" dedupActual ["saturday", "sunday"]
  check "未知の --rule を computeExpiry が拒否する"
    !(computeExpiry ⟨#[("EventDate", .str "2026-01-10"), ("Days", .num 5),
      ("Rule", .str "unknown")]⟩).isOk
  let items := Json.arr #[.obj #[("Price", .num 100), ("Rate", .str "standard")]]
  check "未知の --rounding を computeInvoiceTax が拒否する"
    !(computeInvoiceTax ⟨#[("Items", items), ("Rounding", .str "unknown")]⟩).isOk
  check "未知の --kind を computePenaltyTax が拒否する"
    !(computePenaltyTax ⟨#[("Tax", .num 100000), ("Kind", .str "unknown")]⟩).isOk

/-- コマンド表のメタデータが、同じサブコマンドのパラメータだけを指し、既定値と条件の値が
パラメータの型に合うことを確かめる。 -/
def metadata : TestM Unit := do
  for c in commands do
    for s in c.subcommands do
      let find (name : String) : Option Param := s.params.find? (·.name == name)
      for p in s.params do
        let label := s!"{c.name} {s.name} --{p.name}"
        if let some v := p.default then
          check s!"{label} の既定値は型に合う" (checkValue p v).isOk
          check s!"{label} は既定値を持つので必須でない" !p.required
        for cond in p.appliesWhen do
          match find cond.param with
          | none => check s!"{label} の条件 {cond.param} が表にある" false
          | some q =>
            check s!"{label} の条件 {cond.param} には既定値があるか必須である"
              (q.default.isSome || q.required)
            check s!"{label} の条件の値は {cond.param} の型に合う"
              (cond.values.all fun v => (checkValue q v).isOk)
      for group in s.oneOf do
        check s!"{c.name} {s.name} の OneOf は任意のパラメータを指す"
          (group.all fun name => (find name).any (!·.required))
  let days : Param := { name := "days", type := .nat, help := "日数", minimum := 1 }
  check "下限より小さい整数を拒否する" !(checkValue days (.str "0")).isOk
  check "下限の整数を受理する" (checkValue days (.str "1")).isOk

/-- CLI のテストスイート一覧。 -/
def suites : List (String × TestM Unit) :=
  [("CLI 境界", boundaries), ("CLI のメタデータ", metadata)]

end Ritsuryo.Tests.Cli
