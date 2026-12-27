# ritsuryo Proofs, Architecture & Benchmarks

## How the code is written

Each computation is first written as a definition that follows the structure of the provision (the spec). Depending on executability and performance, code is structured in three ways:

1. **Direct spec execution**: Fast executable specs run directly (for example, 民事訴訟法 第95条第3項 holiday checks).
2. **Fast implementation proved equal to spec**: When a spec is slow, a faster implementation is proved equal to it. Unconditional equalities carry `@[csimp]` (such as 所得税 and 相続税 NTA quick formulas vs. bracket sums), so the compiler rewrites calls automatically. Conditional equalities (such as day-number period arithmetic for valid dates) call the implementation directly.
3. **Specification by postcondition**: When the statute specifies a property of the output (such as rolling an expiry to the first non-holiday, monotonicity, or rounding error bounds), one function is written and theorems prove it satisfies the condition.

Source comments are in Japanese. `docs/basis.md` maps each provision to its spec, implementation, and theorems, and `docs/interpretation.md` records statutory readings.

## Proved properties

Lean checks every theorem during `lake build`. `lake exe basis-report --check` fails if any public theorem depends on an axiom beyond `propext`, `Classical.choice`, and `Quot.sound`, or if a design ID below has no theorem.

| ID | Theorem | Statement |
|---|---|---|
| CAL-1 | `Date.cal1_ofDays_toDays` | date -> day number -> date is the identity on valid proleptic Gregorian dates (`Int` years) |
| CAL-2 | `Date.cal2_toDays_ofDays` | day number -> date -> day number is the identity on all `Int`, and the date is valid |
| CAL-3 | `Date.cal3_lt_iff` | lexicographic date order equals day-number order |
| CAL-4 | `Date.cal4_nextDate` | the naive next day (month end, year end, leap years by cases) is day number + 1 |
| CAL-5 | `Date.cal5_weekday` | the weekday is the day number mod 7, and the next day has the next weekday |
| CAL-6 | `Date.cal6_daysInMonth` | month lengths match the day numbers, and February has 29 days exactly when 閏年ニ関スル件 (in 皇紀) makes the year a leap year |
| PER-1 | `Period.per1_compute_eq_spec` | the implementation's start date, corresponding day, and last day equal the 民法 140 and 143 条 spec |
| PER-2 | `Period.per2_from_beginning` | the 143 条 2 項 formula gives the calendar result for periods starting on the 1st, on 1 January, and on Sunday |
| PER-3 | `Period.per3_weeks_years` | n weeks equals 7n days; n years equals 12n months |
| PER-4 | `Period.per4_not_additive`, `Period.per4_bound_attained`, `Period.per4_bound` | 1 month + 1 month from 2025-01-31 ends on 03-31 vs. 2 months on 03-30; chaining is always 0〜3 days later |
| PER-5 | `Period.per5_monotone` | the last day is monotone in the event date and in the length |
| PER-6 | `Period.per6_months_from_event` | n months after an event end at month end if the event is a month end, else on the event's day n months later (or month end) |
| PER-7 | `Period.per7_national_tax_general` | 国税通則法 10 条 1 項 gives the same last day as 民法 for days, months, and years |
| AGE-1 | `Period.Age.age1_attainment` | the attainment day is the day before the corresponding day; 29 February births attain on 28 February |
| AGE-2 | `Period.Age.age2_monotone_and_steps` | the age is exact between attainment days, monotone in the date, and steps by 1 at each attainment day |
| ROL-1 | `Period.rol1_least_non_holiday` | the rollover result is on or after the date, not a holiday, and every day in between is a holiday |
| ROL-2 | `Period.rol2_idempotent_monotone` | rollover is idempotent, monotone in the date, and monotone in the holiday set |
| ROL-3 | `Period.rol3_procedure_vs_tax` | 国税通則法 10 条 2 項 with 1/2 and 1/3 as general holidays equals 民事訴訟法 95 条 3 項 |
| HOL-1 | `Holiday.hol1_derivation` | the 振替休日 and 国民の休日 functions equal the wording of 祝日法 3 条 2 項 and 3 項 |
| HOL-2 | `Holiday.hol2_nthMonday` | `nthMonday` returns a Monday whose day is in the n-th 7-day block of the month |
| HOL-C1 | `Holiday.holc1_csv_rest_days` | deriving 3 条 2 項 and 3 項 from non-"休日" CSV rows yields exactly the "休日" rows across all years |
| HOL-C2 | `Holiday.holc2_csv_article2` | the 2 条 rules with periods in force (and 2020/2021 Olympic dates) generate exactly the CSV's 国民の祝日 rows |
| HOL-C3 | `Holiday.holc3_csv_provisions` | every CSV row maps to a library statute provision, and special-law rows match the listed dates |
| TAX-1 | `Tax.Income.tax1_quick_eq_spec` | the NTA quick formula for 所得税 equals the 89 条 bracket sum on every amount |
| TAX-2 | `Tax.Inheritance.tax2_quick_eq_spec` | the NTA quick formula for 相続税 equals the 16 条 bracket sum on every amount |
| TAX-3 | `Tax.Income.tax3_monotone` | the tax, base minus tax, and base minus 100-yen-floored tax are monotone in income |
| TAX-4 | `Tax.Income.tax4_marginal_rate` | the bracket sum grows by 5% to 45% of the increase |
| TAX-5 | `Tax.Income.tax5_timber` | 山林所得 tax equals five times the bracket sum on one fifth of the amount |
| TAX-6 | `Tax.Income.tax6_compute` | 所得税 sums the three kinds, adds surtaxes, floors `Payable` to 100 yen, and is monotone |
| TAX-7 | `Tax.Income.tax7_surtax_split` | 2027 total equals 2026 total or is 1 yen less; 143,000 yen is the smallest income where `Payable` differs |
| RND-1 | `Tax.rnd1_floorTo` | flooring to k yen is <= amount, < k below it, a multiple of k, idempotent, and monotone |
| RND-2 | `Tax.rnd2_incidentalFinal` | 附帯税 rounding (dropped below 1,000 or 5,000 yen) is monotone, <= amount, and 0 or >= minimum |
| CON-1 | `Tax.Consumption.con1_combined_rate` | 7.8% and 6.24% plus 22/78 of themselves equal 10% and 8% |
| CON-2 | `Tax.Consumption.con2_per_rate_rounding` (+3) | per-item vs. per-rate rounding differs by at most n - 1 yen across all rounding modes and price bases |
| DEL-1 | `Tax.Delinquency.del1_special_rates_le` | special 延滞税 rates never exceed 7.3% / 14.6%; 利子税 rate never exceeds 7.3% |
| DEL-2 | `Tax.Delinquency.del2_additive_monotone` | unfloored delinquency tax is additive over period splits, monotone, and equals the segment sum |
| DEL-3 | `Tax.Delinquency.del3_no_accrual_by_legal_due_date` | payment on or before statutory due date yields zero accrual days, no segments, and zero tax |
| DEL-4 | `Tax.Delinquency.del4_interest_tax` | 利子税 floors tax to 10,000 yen, is 0 if end <= start, <= 7.3%/yr, and is a 100-yen multiple (0 or >= 1,000 yen) |
| PEN-1 | `Tax.Penalty.pen1_no_return_tiers` | 無申告加算税 tiers of 66 条 3 項 match 2 項 up to 300万円 and are monotone |
| PEN-2 | `Tax.Penalty.pen2_compute` | accepted 加算税 is <= half of 10,000-yen-floored tax and is a 100-yen multiple (0 or >= 5,000 yen) |
| INH-1 | `Tax.Inheritance.inh1_statutory_shares` | 民法 900 条 shares are positive, sum to 1, and half-blood siblings receive half of full-blood siblings |
| INH-2 | `Tax.Inheritance.inh2_compute` | 相続税の総額 is 0 up to 基礎控除額, floored to 100 yen, and monotone |
| INH-3 | `Tax.Inheritance.inh3_heir_limit` | up to 1,000 heirs checked computation equals unchecked; above 1,000 returns no result |

## Experiments & Holiday Data

- **Experiments (`Ritsuryo.Experiments.*`)**: Separate Lake library excluded from `import Ritsuryo`. Includes the [2025 basic-deduction experiment](interpretation.md#basic-deduction-experiment-2025-residents) (`nix develop --command lake exe tax-cliffs`) and [literal read-as experiments](interpretation.md#literal-read-as-experiments).
- **Holiday data**: `data/syukujitsu.csv` (Cabinet Office CSV, 1,067 rows from 1955-01-01 to 2027-11-23) is compiled into `Ritsuryo/Holiday/Data/Generated.lean` by `scripts/gen_holidays.py` so builds need no network access. A monthly GitHub Actions workflow checks for upstream CSV updates.

## Speed and Binary Size

The released `ritsuryo` executable is 3.4 MB (x86_64-linux, bundling the Lean runtime, GMP, and libuv; only libc is external) and runs in ~6 ms with 8.4〜10.5 MiB peak memory (`hyperfine -N --warmup 20 --runs 300` on v0.5.0, NixOS):

| Command | Time |
|---|---|
| `--version` | 4.5 ms ± 1.3 ms |
| `income-tax compute-tax` | 6.4 ms ± 1.2 ms |
| `deadline compute-appeal-deadline` (6-day rollover) | 6.2 ms ± 1.5 ms |
| `delinquency-tax compute-tax` (290 days) | 5.9 ms ± 1.3 ms |
| `holiday list-holidays --output table` | 6.3 ms ± 1.2 ms |

See [measurements.md](measurements.md) for build-time and binary-size measurements.

## Releases & Repository Layout

Dispatch releases on `master` via `gh workflow run release.yml --ref master -f version_bump=patch` (`patch`, `minor`, or `major`).

- `Ritsuryo/Calendar/`, `Ritsuryo/Period/`, `Ritsuryo/Holiday/`, `Ritsuryo/Tax/`: Specs, implementations, and proofs
- `Ritsuryo/Law.lean`, `Basis.lean`, `Audit.lean`: Statutes, e-Gov IDs, `@[ritsuryo_basis]`, report and audit
- `Ritsuryo/Cli/`, `Main.lean`, `BasisReport.lean`, `TaxCliffs.lean`: CLI and executables
- `Tests/`, `TestMain.lean`, `audit/`, `scripts/`, `data/`: Tests, `leanassay` mutation audit, generators, and Cabinet Office CSV
