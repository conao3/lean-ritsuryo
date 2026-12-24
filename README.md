<p align="center">
  <img src="docs/assets/banner.png" alt="ritsuryo: Japanese statutory computation, with proofs" width="880">
</p>

<p align="center"><strong>Japanese statutory computation, with proofs</strong></p>

<p align="center">
  <a href="https://github.com/conao3/lean-ritsuryo/releases/latest"><img src="https://img.shields.io/github/v/release/conao3/lean-ritsuryo" alt="Latest release"></a>
  <a href="https://github.com/conao3/lean-ritsuryo/actions/workflows/ci.yml"><img src="https://github.com/conao3/lean-ritsuryo/actions/workflows/ci.yml/badge.svg?branch=master" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/conao3/lean-ritsuryo" alt="License: Apache-2.0"></a>
  <a href="lean-toolchain"><img src="https://img.shields.io/badge/Lean-v4.35.0-blue" alt="Lean v4.35.0"></a>
  <a href="https://github.com/conao3/lean-ritsuryo/stargazers"><img src="https://img.shields.io/github/stars/conao3/lean-ritsuryo?style=flat" alt="GitHub stars"></a>
</p>

<p align="center">
  <a href="#install">Install</a> |
  <a href="https://github.com/conao3/lean-ritsuryo/releases">Releases</a> |
  <a href="#examples">Examples</a> |
  <a href="docs/basis.md">Basis</a> |
  <a href="docs/interpretation.md">Interpretation</a> |
  <a href="https://aixiv.online/abs/2611.00464">Paper</a> |
  <a href="README-ja.md">日本語</a>
</p>

# ritsuryo

A deadline or a tax amount under Japanese law depends on details that are easy to miss: whether the first day counts, which days move a deadline, where a fraction is dropped, which year's rate applies. A result that comes without its provisions can't be checked against the statute.

ritsuryo is a library and CLI, written in Lean 4, that computes periods and taxes under Japanese law. One command gives the result together with the provisions it rests on:

```console
$ ritsuryo deadline compute-appeal-deadline --served-date 2026-12-15 | jq -c '.Result, .Basis[5]'
{"Deadline":"2027-01-04","Period":"控訴期間","Invariable":true}
{"Law":"民事訴訟法","Article":"第95条第3項","LawId":"408AC0000000109"}
```

| Judgment served on 2026-12-15 | Deadline for 控訴 |
|---|---|
| Before: adding 2 weeks to the date | 2026-12-29, a day on which the period can't end |
| After: `ritsuryo` | 2027-01-04, moved past 12/29〜1/3 under 民事訴訟法 第95条第3項 |

The library's functions come with proofs that they compute what the provisions say, and the CLI computes by calling them. The Lake package and the CLI are both named `ritsuryo`. [How the code is written](#how-the-code-is-written) explains what the proofs connect, and [Proved properties](#proved-properties) lists them.

It covers these provisions:

- Periods: 民法 第140条〜第143条, 年齢計算ニ関スル法律, 国税通則法 第10条, 民事訴訟法 第95条, 第285条, 第313条, 第332条, 所得税法 第120条
- Holidays: 国民の祝日に関する法律 第2条, 第3条
- 所得税: 所得税法 第89条, with 復興特別所得税 and 防衛特別所得税
- 相続税: 相続税法 第15条, 第16条, with the shares of 民法 第900条
- 消費税: 消費税法 第29条, 消費税法施行令 第70条の10
- 延滞税 and 利子税: 国税通則法 第60条, 第64条, 租税特別措置法 第93条, 第94条
- 加算税: 国税通則法 第65条〜第68条
- Rounding: 国税通則法 第118条, 第119条

## Install

Download the archive for your platform from the [releases](https://github.com/conao3/lean-ritsuryo/releases). There are 3: x86_64-linux, aarch64-linux, and aarch64-darwin. The `ritsuryo` binary inside runs as long as the C library is there.

```console
$ curl -sSfL https://github.com/conao3/lean-ritsuryo/releases/download/v0.5.1/ritsuryo-x86_64-linux.tar.gz | tar -xz
$ ./ritsuryo --version
ritsuryo 0.5.1
```

With Nix, `nix run github:conao3/lean-ritsuryo -- help` runs it.

## Examples

Every calculation subcommand prints a JSON object with `Result`, `Steps`, `Basis`, `Assumptions`, `Data`, and `SchemaVersion` (see [Output](#output)).

The examples below pipe the output to `jq` to pick out only part of it. The outputs are copied as the commands printed them.

### 所得税

For 2026 年分 with 課税総所得金額 7,000,000 円, the 所得税 is 974,000 円. That's the same as the amount computed with the NTA quick table (7,000,000 × 23% − 636,000).

復興特別所得税 is 2.1% of the 所得税, rounded down to the yen. `Payable` is the sum of the two, rounded down to 100 yen.

```console
$ ritsuryo income-tax compute-tax --tax-year 2026 --taxable-income 7000000
{
    "Result": {
        "IncomeTax": 974000,
        "ReconstructionTax": 20454,
        "DefenseTax": 0,
        "Total": 994454,
        "Payable": 994400
    },
    "Steps": {
        "TaxYear": 2026,
        "TaxableIncome": {
            "Input": 7000000,
            "Base": 7000000,
            "Tax": 974000
        },
        "TaxableRetirementIncome": {
            "Input": 0,
            "Base": 0,
            "Tax": 0
        },
        "TaxableTimberIncome": {
            "Input": 0,
            "Base": 0,
            "Tax": 0
        },
        "ReconstructionRate": "2.1%",
        "DefenseRate": "0.0%"
    },
    "Basis": [
        {
            "Law": "所得税法",
            "Article": "第89条第1項",
            "LawId": "340AC0000000033"
        },
        {
            "Law": "国税通則法",
            "Article": "第118条第1項",
            "LawId": "337AC0000000066"
        },
        {
            "Law": "東日本大震災からの復興のための施策を実施するために必要な財源の確保に関する特別措置法",
            "Article": "第9条第1項",
            "LawId": "423AC0000000117"
        },
        {
            "Law": "東日本大震災からの復興のための施策を実施するために必要な財源の確保に関する特別措置法",
            "Article": "第13条",
            "LawId": "423AC0000000117"
        },
        {
            "Law": "東日本大震災からの復興のための施策を実施するために必要な財源の確保に関する特別措置法",
            "Article": "第24条第2項",
            "LawId": "423AC0000000117"
        }
    ],
    "Assumptions": [
        "入力は所得控除の後の課税総所得金額、課税退職所得金額、課税山林所得金額で、千円未満を切り捨てて税率表を当てる",
        "課税山林所得金額は、五分の一の金額に税率表を当てて五を掛ける（5 分 5 乗）",
        "基準所得税額は第89条の税額とし、税額控除（配当控除・外国税額控除など）はないものとする",
        "復興特別所得税・防衛特別所得税は一円未満を切り捨てる",
        "Payable は所得税と特別所得税の合計の百円未満を切り捨てた額で、源泉徴収税額と予定納税額を引く前の額"
    ],
    "Data": {},
    "SchemaVersion": "1"
}
```

From 2027 年分, the 復興特別所得税 is 1.1% and the 防衛特別所得税 is 1%.

```console
$ ritsuryo income-tax compute-tax --tax-year 2027 --taxable-income 7000000 | jq .Result
{
  "IncomeTax": 974000,
  "ReconstructionTax": 10714,
  "DefenseTax": 9740,
  "Total": 994454,
  "Payable": 994400
}
```

Passing a year the computation doesn't cover ends the CLI with exit code 254.

```console
$ ritsuryo income-tax compute-tax --tax-year 2014 --taxable-income 7000000
ritsuryo: error: 2014 年分は扱えない。所得税法第89条の現行の税率表は平成27年分（2015 年分）以後に適用される
$ echo $?
254
```

### 相続税

An example where 課税価格の合計 is 2 億円 and the heirs are a spouse and two children. The 基礎控除 is 3,000 万円 + 600 万円 × 3 heirs = 4,800 万円.

課税価格の合計 minus the 基礎控除, 1 億 5,200 万円, is split by the 法定相続分, and the 16 条 rates are applied to each heir's amount. Adding up those taxes gives the 相続税の総額.

```console
$ ritsuryo inheritance-tax compute-total-tax --taxable-value-total 200000000 --spouse --biological-children 2 | jq '{Result, Steps}'
{
  "Result": {
    "TotalTax": 27000000
  },
  "Steps": {
    "TaxableValueTotal": 200000000,
    "HeirCount": 3,
    "BasicDeduction": 48000000,
    "TaxableEstate": 152000000,
    "Heirs": [
      {
        "Heir": "spouse",
        "Share": "1/2",
        "Acquired": 76000000,
        "Tax": 15800000
      },
      {
        "Heir": "child",
        "Share": "1/4",
        "Acquired": 38000000,
        "Tax": 5600000
      },
      {
        "Heir": "child",
        "Share": "1/4",
        "Acquired": 38000000,
        "Tax": 5600000
      }
    ],
    "TotalBeforeRounding": 27000000
  }
}
```

Next, the 法定相続分 when the heirs are a spouse, two full-blood siblings, and one half-blood sibling (民法 第900条第3号, 第4号).

```console
$ ritsuryo inheritance-tax compute-statutory-shares --spouse --full-siblings 2 --half-siblings 1 | jq -r '.Result.Shares[] | [.Heir, .Share] | @tsv'
spouse	3/4
full-sibling	1/10
full-sibling	1/10
half-sibling	1/20
```

### 消費税

This computes the tax to print on an 適格請求書, per rate. Pass the items to `--items` in the shorthand syntax. Add `--price-basis inclusive` when passing tax-inclusive prices.

```console
$ ritsuryo consumption-tax compute-invoice-tax --items Price=1000,Rate=standard Price=540,Rate=reduced --rounding half-up | jq .Result
{
  "Taxes": [
    {
      "Rate": "standard",
      "RatePercent": 10,
      "PriceTotal": 1000,
      "Tax": 100
    },
    {
      "Rate": "reduced",
      "RatePercent": 8,
      "PriceTotal": 540,
      "Tax": 43
    }
  ],
  "TotalTax": 143
}
```

### 延滞税, 利子税, and 加算税

The 延滞税 on a tax of 1,000,000 円 with 法定納期限 2026-03-16 and payment on 2026-07-31. The 延滞税 rate goes up once 2 months have passed from the day after the 納期限, so the CLI splits the period on that day.

Each segment's amount is rounded down to the yen, and their sum is rounded down to 100 yen.

```console
$ ritsuryo delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 --payment-date 2026-07-31 | jq .Result
{
  "DelinquencyTax": 23600
}
$ ritsuryo delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 --payment-date 2026-07-31 | jq -c '.Steps.Segments[]'
{"From":"2026-03-17","To":"2026-05-16","Days":61,"Rate":"2.8%","Band":"within-two-months","Amount":4679}
{"From":"2026-05-17","To":"2026-07-31","Days":76,"Rate":"9.1%","Band":"after-two-months","Amount":18947}
```

Next, the 利子税 when the 納期限 is extended from 2026-03-16 to 2026-06-15.

```console
$ ritsuryo interest-tax compute-tax --tax 1000000 --from-date 2026-03-16 --to-date 2026-06-15 | jq .Result
{
  "InterestTax": 3200
}
```

The 無申告加算税 on a tax of 4,000,000 円. `--timing` is left at its default, `after-prediction` (a return filed after the 決定 was foreseen, or the 決定 itself).

The rate is 15% on the part of the tax up to 50 万円, 20% on the part up to 300 万円, and 30% on the part above 300 万円 (国税通則法 第66条第1項, 第3項).

```console
$ ritsuryo penalty-tax compute-tax --kind no-return --tax 4000000 | jq .Result
{
  "PenaltyTax": 875000
}
```

### Periods and deadlines

The 控訴期間 when a judgment is served on 2026-12-15. The last day of the 2 weeks is 2026-12-29, but that day falls in the 年末年始. 民事訴訟法 第95条第3項 therefore moves the last day to 2027-01-04.

```console
$ ritsuryo deadline compute-appeal-deadline --served-date 2026-12-15 | jq '{Result, RolledOver: [.Steps.RolledOverDays[].Date]}'
{
  "Result": {
    "Deadline": "2027-01-04",
    "Period": "控訴期間",
    "Invariable": true
  },
  "RolledOver": [
    "2026-12-29",
    "2026-12-30",
    "2026-12-31",
    "2027-01-01",
    "2027-01-02",
    "2027-01-03"
  ]
}
```

A period of 1 month from 2026-01-31 ends on 2026-02-28. The 応当日 would be 2026-02-31, which doesn't exist, so the period ends on the last day of that month (民法 第143条第2項ただし書).

```console
$ ritsuryo period compute-expiry --event-date 2026-01-31 --months 1 | jq .Result
{
  "ExpiryDate": "2026-02-28"
}
```

The 所得税 確定申告期限 for 2026 年分 is as follows (所得税法 第120条第1項).

```console
$ ritsuryo deadline get-income-tax-return-deadline --tax-year 2026 | jq .Result
{
  "Deadline": "2027-03-15"
}
```

A person born on 29 February attains 18 on 28 February (年齢計算ニ関スル法律, 民法 第143条).

```console
$ ritsuryo age get-attainment-date --birth-date 2008-02-29 --age 18 | jq .Result
{
  "AttainmentDate": "2026-02-28"
}
```

### Holidays

This lists the holidays of 2027 with their class and the provision behind each.

```console
$ ritsuryo holiday list-holidays --year 2027 | jq -r '.Result.Holidays[] | [.Date, .Name, .Class, .Article] | @tsv'
2027-01-01	元日	national-holiday	国民の祝日に関する法律 第2条
2027-01-11	成人の日	national-holiday	国民の祝日に関する法律 第2条
2027-02-11	建国記念の日	national-holiday	国民の祝日に関する法律 第2条
2027-02-23	天皇誕生日	national-holiday	国民の祝日に関する法律 第2条
2027-03-21	春分の日	national-holiday	国民の祝日に関する法律 第2条
2027-03-22	休日	substitute-holiday	国民の祝日に関する法律 第3条第2項
2027-04-29	昭和の日	national-holiday	国民の祝日に関する法律 第2条
2027-05-03	憲法記念日	national-holiday	国民の祝日に関する法律 第2条
2027-05-04	みどりの日	national-holiday	国民の祝日に関する法律 第2条
2027-05-05	こどもの日	national-holiday	国民の祝日に関する法律 第2条
2027-07-19	海の日	national-holiday	国民の祝日に関する法律 第2条
2027-08-11	山の日	national-holiday	国民の祝日に関する法律 第2条
2027-09-20	敬老の日	national-holiday	国民の祝日に関する法律 第2条
2027-09-23	秋分の日	national-holiday	国民の祝日に関する法律 第2条
2027-10-11	スポーツの日	national-holiday	国民の祝日に関する法律 第2条
2027-11-03	文化の日	national-holiday	国民の祝日に関する法律 第2条
2027-11-23	勤労感謝の日	national-holiday	国民の祝日に関する法律 第2条
```

### Input from a file

A value starting with `file://` is read from that file. A structure list such as `--items` can be read from a JSON file.

```console
$ cat items.json
[{"Price": 1000, "Rate": "standard"}, {"Price": 540, "Rate": "reduced"}]
$ ritsuryo consumption-tax compute-invoice-tax --items file://items.json --rounding half-up | jq .Result.TotalTax
143
```

## Development

```console
$ nix develop                # Lean 4.35.0 (lake), leankeel, make, python3, hyperfine
$ make check                 # format, lint, holiday data check, proofs, proof hygiene, tests, basis report and axiom audit
$ make audit                 # break the tax functions in small ways and check that the theorems reject each version (needs network)
$ make basis                 # regenerate docs/basis.md from the @[ritsuryo_basis] attributes
$ make holidays              # regenerate Ritsuryo/Holiday/Data/Generated.lean from data/syukujitsu.csv
$ make fetch-holidays        # download the Cabinet Office CSV, then regenerate
$ nix build                  # build the CLI into ./result/bin/ritsuryo
$ nix run . -- help
```

In CI and the dev shell, `make check` runs `lake build --wfail` and
[leankeel](https://github.com/conao3/rust-leankeel) on the library, executables and tests.
The rules in `leankeel.toml` forbid proof holes, custom or nonstandard axioms, unsafe
declarations, external declarations and `implemented_by` overrides.

`make audit` builds the Lake package in `audit/`, which runs [leanassay](https://github.com/conao3/lean-leanassay) on the tax computations. It fails when a broken version changes a result and still satisfies every theorem. It is separate from `make check` because it downloads leanassay.

Running `lake build` after deleting the build output checks every proof in about 26 s.

## CLI

The CLI arguments are written in the same grammar as the AWS CLI.

```console
$ ritsuryo [global options] <command> <subcommand> [--parameter value ...]
```

- Parameters are `--kebab-case`. Booleans are `--flag` / `--no-flag`, and lists are space-separated.
- Booleans take no value, and `--name=value` is not accepted; separate the name and the value with a space.
- A value starting with `file://` is read from that file, up to 1 MiB. Only regular files and `file:///dev/stdin` are read. `--no-file-uri`, or the environment variable `RITSURYO_NO_FILE_URI=1`, rejects such values; use it when the arguments come from someone else.
- A parameter that the computation wouldn't use is an error when it is passed, such as `--holiday-classes` without `--rollover-rule civil-142`.
- List parameters accept separate shell arguments, a single quoted JSON array, or a JSON array read from `file://`. For structure lists, use shorthand such as `--items Price=1000,Rate=standard Price=540,Rate=reduced` or an array of JSON objects. Each object must contain each declared field exactly once. JSON numbers must be integers; pass fractions such as `"1.8"` as strings for decimal parameters.
- `help` works at every level: `ritsuryo help`, `ritsuryo period help`, `ritsuryo period compute-expiry help`. `--help` and `-h` do the same. `help` and `--version` accept no other option.

| command | subcommand | Computes |
|---|---|---|
| `period` | `compute-expiry` | The last day of a period in days, weeks, months, or years (`--rule civil` for 民法 140〜143 条, `--rule national-tax-general` for 国税通則法 10 条 1 項), optionally rolled over with `--rollover-rule` |
| `period` | `compute-rollover` | Rollover of a date under `civil-142`, `civil-procedure-95`, or `national-tax-10` |
| `age` | `get-attainment-date` | The day a person attains an age |
| `age` | `compute-age` | The age at the end of a day |
| `holiday` | `list-holidays` | The year's holidays with their class (祝日法 2 条, 3 条 2 項, 3 条 3 項, special laws) |
| `holiday` | `check-holiday` | Which holiday classes and rollover rules apply to a date |
| `deadline` | `compute-appeal-deadline` | 控訴期間 (民事訴訟法 285 条): two weeks from service, rolled over under 95 条 3 項 |
| `deadline` | `compute-final-appeal-deadline` | 上告期間 (313 条, 285 条) |
| `deadline` | `compute-immediate-appeal-deadline` | 即時抗告期間 (332 条): one week from notice |
| `deadline` | `get-income-tax-return-deadline` | The 所得税 final return deadline (所得税法 120 条 1 項, 国税通則法 10 条 2 項) |
| `income-tax` | `compute-tax` | 所得税 on 課税総所得金額, 課税退職所得金額, and 課税山林所得金額 (5 分 5 乗), with 復興特別所得税 and 防衛特別所得税 by tax year (2015 年分 and later) |
| `inheritance-tax` | `compute-total-tax` | 相続税の総額 from the total 課税価格 and the heirs (基礎控除, 法定相続分, 16 条 table) |
| `inheritance-tax` | `compute-statutory-shares` | 法定相続分 under 民法 900 条 |
| `consumption-tax` | `compute-invoice-tax` | The tax per rate on an 適格請求書, tax-exclusive or tax-inclusive, rounded down, up, or half up |
| `delinquency-tax` | `compute-tax` | 延滞税 from the 法定納期限, 納期限, and payment day, split where the rate changes |
| `interest-tax` | `compute-tax` | 利子税 over a period |
| `penalty-tax` | `compute-tax` | 過少申告加算税, 無申告加算税, 不納付加算税, and 重加算税 by the timing of the return or payment |

### Describe a subcommand

Use `--describe` to inspect a subcommand without providing its calculation inputs or running it:

```console
$ ritsuryo consumption-tax compute-invoice-tax --describe | jq .Parameters
```

The output is always JSON. It contains the command names, parameter names and PascalCase keys,
required flags, types (including allowed values and structure fields), and an illustrative
`OutputExample` from the help text. That example is not the result of a calculation.

These fields describe the constraints that a form or a validator needs:

- `Default` on a parameter: the value used when it is not passed. It is absent when there is none.
- `Minimum` on a parameter: the smallest integer accepted. It is absent when the minimum is 0.
- `AppliesWhen` on a parameter: the values of other parameters under which it is used. Passing it otherwise is an error, so a form should leave it out.
- `OneOf` on the subcommand: groups of parameters of which exactly one is passed.

```console
$ ritsuryo period compute-expiry --describe | jq -c '.OneOf, (.Parameters[] | select(.Name == "weeks") | {Minimum, AppliesWhen})'
[["days","weeks","months","years"]]
{"Minimum":1,"AppliesWhen":[{"Parameter":"rule","Values":["civil"]}]}
```

### Output

The CLI prints a JSON object whose keys are PascalCase.

- `Result`: the result of the computation.
- `Steps`: the intermediate values, such as the start date, corresponding day, last day before rollover, skipped days, and tax per bracket.
- `Basis`: the statute, provision, and e-Gov law ID behind the result. `LawId` is empty for the special laws of 1959, 1989, 1990, and 1993, which e-Gov doesn't carry.
- `Assumptions`: the readings and inputs the result depends on.
- `Data`: `HolidayCsv` (the holiday CSV's source, Last-Modified, SHA-256, and year range) when holidays were used, `SpecialBaseRates` (source and per-year rates) for `delinquency-tax` and `interest-tax`, and `{}` otherwise.
- `SchemaVersion`.

For `--special-base-rates`, provide at most one override per year. `Data.SpecialBaseRates.Years` lists each effective rate once, with overrides replacing built-in rates for the same year. For `interest-tax`, equal start and end dates produce a zero-day period. For `delinquency-tax`, a payment on or before the 法定納期限 gives 0 yen, and `Assumptions` says so.

`--output` picks the output format from `json` (default), `text`, and `table`. `text` is tab-separated like the AWS CLI, and top-level scalars such as `SchemaVersion` are printed last as `KEY<TAB>value` lines. Error messages are written to standard error in Japanese, prefixed with `ritsuryo: error: `.

### Exit codes

| Code | Meaning |
|---|---|
| 0 | Success |
| 252 | Command or parameter error, including a combination the statute doesn't cover (重加算税 before the 調査通知), a parameter the computation wouldn't use, a period length or an age of 0, and a `file://` value when those are disabled |
| 254 | Input outside what the computation covers: a nonexistent date, a year outside the holiday data, a date outside the years 0001 to 9999, whether passed or computed, dates in the wrong order (as-of before birth, payment period or 納期限 reversed), more than 1,000 heirs, a tax year before 2015 or after 2047, a delinquency or interest period or override rate before 2014, a year without a 特例基準割合 |
| 255 | Any other failure, such as a file that can't be read, isn't a regular file, or exceeds 1 MiB |

A date before 1873-01-01 is read as a proleptic Gregorian date, and `Assumptions` says so. Tax years 2028 to 2047 are computed with the rates in force for 2027, which `Assumptions` also states.

## How the code is written

Each computation is first written as a definition that follows the structure of the provision; below, that definition is called the spec. Lean definitions run, so a spec can sometimes do the computation as it is. Whether the spec can be run decides how the code is written, in 3 ways.

First, the spec runs as it is. Deciding which days 民事訴訟法 第95条第3項 treats as holidays is a function that lists the days the provision lists, and it is fast enough, so the rollover calls this spec directly.

Second, the spec is slow to run, and a separate, faster implementation is written. A theorem proves that the implementation agrees with the spec. If they agree on every input, the theorem carries `@[csimp]`. The 所得税 and 相続税 rate tables are this case: the spec that adds up the tax bracket by bracket and the NTA quick formula give the same tax on every amount. The compiler rewrites calls to the spec into calls to the quick formula, so the library functions call the spec in the source and the quick formula is what runs. If they agree only under a condition, `@[csimp]` can't be used, and the library functions call the implementation directly. Periods are this case: the implementation that computes on day numbers (days from a fixed date) agrees with the spec only for dates that exist.

Third, the spec fixes a condition on the result rather than a procedure. Rolling an expiry that falls on a holiday over to the first day that isn't one is such a condition. For computations like this there is one function, and a theorem proves that its result meets the condition. Most theorems take this form, including monotonicity and the upper bound on the difference rounding makes.

The comments in the source are in Japanese. The header of each file lists the provisions it implements, which definitions are specs and which are implementations, and what each theorem proves.

`docs/basis.md` is a table from each provision to its spec, implementation, and theorems. `docs/interpretation.md` records how each provision was read when it was implemented.

The name comes from *ritsuryo* (律令), Japan's first codified legal system (*ritsu* for penal law, *ryo* for administrative and civil rules), matching the design of encoding written statutory provisions with formal proofs.

## Proved properties

Lean checks every theorem during `lake build`. No theorem's proof uses `sorry`, `admit`, or `native_decide`.

`lake exe basis-report --check` fails if a public theorem depends on an axiom beyond `propext`, `Classical.choice`, and `Quot.sound`, or if a design ID below has no theorem.

| ID | Theorem | Statement |
|---|---|---|
| CAL-1 | `Date.cal1_ofDays_toDays` | date → day number → date is the identity on valid proleptic Gregorian dates (`Int` years) |
| CAL-2 | `Date.cal2_toDays_ofDays` | day number → date → day number is the identity on all `Int`, and the date is valid |
| CAL-3 | `Date.cal3_lt_iff` | lexicographic date order equals day-number order |
| CAL-4 | `Date.cal4_nextDate` | the naive next day (month end, year end, leap years by cases) is day number + 1 |
| CAL-5 | `Date.cal5_weekday` | the weekday is the day number mod 7, and the next day has the next weekday |
| CAL-6 | `Date.cal6_daysInMonth` | month lengths match the day numbers, and February has 29 days exactly when 閏年ニ関スル件 (in 皇紀) makes the year a leap year |
| PER-1 | `Period.per1_compute_eq_spec` | the implementation's start date, corresponding day, and last day equal the 民法 140 and 143 条 spec |
| PER-2 | `Period.per2_from_beginning` | the 143 条 2 項 formula gives the calendar result for periods starting on the 1st, on 1 January, and on Sunday |
| PER-3 | `Period.per3_weeks_years` | n weeks equals 7n days; n years equals 12n months |
| PER-4 | `Period.per4_not_additive`, `Period.per4_bound_attained`, `Period.per4_bound` | 1 month + 1 month from 2025-01-31 ends on 03-31 but 2 months ends on 03-30; from 2025-01-29 the chained periods end 3 days later (03-31 against 03-28); chaining is always 0〜3 days later |
| PER-5 | `Period.per5_monotone` | the last day is monotone in the event date and in the length |
| PER-6 | `Period.per6_months_from_event` | n months after an event end at the end of the month if the event is a month end, else on the event's day n months later (or that month's end) |
| PER-7 | `Period.per7_national_tax_general` | 国税通則法 10 条 1 項 gives the same last day as 民法 for days, months, and years |
| AGE-1 | `Period.Age.age1_attainment` | the attainment day is the day before the corresponding day; 29 February births attain on 28 February |
| AGE-2 | `Period.Age.age2_monotone_and_steps` | the age is exact between attainment days, monotone in the date, and steps by exactly 1 at each attainment day |
| ROL-1 | `Period.rol1_least_non_holiday` | the rollover result is on or after the date, not a holiday, and every day in between is a holiday |
| ROL-2 | `Period.rol2_idempotent_monotone` | rollover is idempotent, monotone in the date, and monotone in the holiday set |
| ROL-3 | `Period.rol3_procedure_vs_tax` | 国税通則法 10 条 2 項 with 1/2 and 1/3 as general holidays equals 民事訴訟法 95 条 3 項, and they agree on every other day either way |
| HOL-1 | `Holiday.hol1_derivation` | the 振替休日 and 国民の休日 functions equal the wording of 祝日法 3 条 2 項 and 3 項 |
| HOL-2 | `Holiday.hol2_nthMonday` | `nthMonday` returns a Monday whose day is in the n-th 7-day block of the month |
| HOL-C1 (check) | `Holiday.holc1_csv_rest_days` | for every year in the CSV, deriving 3 条 2 項 and 3 項 (in the version in force on each day) from the non-"休日" rows of that year and the years before and after it yields exactly the "休日" rows; decided by the kernel |
| HOL-C2 (check) | `Holiday.holc2_csv_article2` | for every year in the CSV, the 2 条 rules with their periods in force (and the 2020 and 2021 Olympic dates) generate exactly the CSV's 国民の祝日 rows, with one 春分の日 and one 秋分の日 taken from the CSV; decided by the kernel |
| HOL-C3 (check) | `Holiday.holc3_csv_provisions` | every row of the CSV gets a provision whose statute is in the library's list, and the rows resting on a special law are exactly the listed dates; decided by the kernel |
| TAX-1 | `Tax.Income.tax1_quick_eq_spec` | the NTA quick formula for 所得税 equals the 89 条 sum over brackets for every amount, and the implementation's tax equals the bracket sum on the 1,000-yen-floored amount |
| TAX-2 | `Tax.Inheritance.tax2_quick_eq_spec` | the same for the 相続税法 16 条 table |
| TAX-3 | `Tax.Income.tax3_monotone` | the tax, the base minus the tax, and the base minus the 100-yen-floored tax are monotone in the income |
| TAX-4 | `Tax.Income.tax4_marginal_rate` | the bracket sum grows by 5% to 45% of the increase; the implementation's tax within 999 yen of slack |
| TAX-5 | `Tax.Income.tax5_timber` | the implementation's 山林所得 tax equals five times the bracket sum on one fifth of the amount, which has no fraction |
| TAX-6 | `Tax.Income.tax6_compute` | the 所得税 is the sum over the three kinds of income, the total adds the two surtaxes, `Payable` is the largest multiple of 100 not above the total, and it is monotone in each income |
| TAX-7 | `Tax.Income.tax7_surtax_split` | the 2027 total equals the 2026 total or is 1 yen less, and 143,000 yen is the smallest 課税総所得金額 at which `Payable` differs (7,300 yen in 2026, 7,200 yen in 2027) |
| RND-1 | `Tax.rnd1_floorTo` | flooring to k yen is at most the amount, less than k below it, a multiple of k, idempotent, and monotone |
| RND-2 | `Tax.rnd2_incidentalFinal` | the 附帯税 rounding (dropped below 1,000 or 5,000 yen) is monotone, at most the amount, and 0 or at least the minimum |
| CON-1 | `Tax.Consumption.con1_combined_rate` | 7.8% and 6.24% plus 22/78 of themselves are 10% and 8% |
| CON-2 | `Tax.Consumption.con2_per_rate_rounding`, `Tax.Consumption.con2_floor_per_item_le`, `Tax.Consumption.con2_ceil_per_rate_le`, `Tax.Consumption.con2_halfUp_either_direction` | rounding each of n items and rounding the total differ by at most n − 1 yen, for every rounding mode and price basis; with floor the per-item sum is never larger than the per-rate tax, with ceiling never smaller, and with half-up it can be either |
| DEL-1 | `Tax.Delinquency.del1_special_rates_le` | the special 延滞税 rates never exceed 7.3% and 14.6%, and the 利子税 rate never exceeds 7.3% |
| DEL-2 | `Tax.Delinquency.del2_additive_monotone` | the unfloored amount (the sum over days of tax × rate) is additive over splitting the period, monotone in the tax and the length, and equals the sum over the implementation's segments |
| DEL-3 | `Tax.Delinquency.del3_no_accrual_by_legal_due_date` | payment on or before the statutory due date starts counting on the day after that date and produces zero accrual days, no rate segments, and zero delinquency tax |
| DEL-4 | `Tax.Delinquency.del4_interest_tax` | the 利子税 uses the 10,000-yen-floored tax and the days from the day after the start date to the end date, is 0 when the end date is not after the start date, never exceeds 7.3% a year, and is a multiple of 100 that is 0 or at least 1,000 yen |
| PEN-1 | `Tax.Penalty.pen1_no_return_tiers` | the 無申告加算税 tiers of 66 条 3 項 equal the 2 項 wording up to 300万円 and are monotone in the tax |
| PEN-2 | `Tax.Penalty.pen2_compute` | every accepted 加算税 is at most half of the 10,000-yen-floored tax, and is a multiple of 100 that is 0 or at least 5,000 yen |
| INH-1 | `Tax.Inheritance.inh1_statutory_shares` | the 民法 900 条 shares are positive and sum to 1, and a half-blood sibling gets half of a full-blood sibling |
| INH-2 | `Tax.Inheritance.inh2_compute` | the 相続税の総額 is 0 up to the 基礎控除額, the heirs' amounts add up to at most the 課税遺産総額, the total is floored to 100 yen, and it is monotone in the 課税価格の合計額 |
| INH-3 | `Tax.Inheritance.inh3_heir_limit` | up to 1,000 heirs the checked computation equals the unchecked one, and above that it returns no result |

## Experiments

Two experiments use the library's definitions on questions outside the CLI. They are in the separate Lake library `Experiments` (`Ritsuryo.Experiments.*`), which `import Ritsuryo` and the default build leave out.

- The [2025 basic-deduction experiment](docs/interpretation.md#basic-deduction-experiment-2025-residents) composes income deductions with the tax calculation, searches income boundaries, and rechecks eight reversals with kernel proofs. Run it with `nix develop --command lake exe tax-cliffs`.
- The [literal read-as experiment](docs/interpretation.md#literal-read-as-experiments) has nine kernel-checked theorems that reproduce a spelling mismatch across two Immigration Act revisions and an order-dependent substitution chain in the Fishery Industry Cooperative Act. These are claims about the encoded texts, with source fixtures and a checked encoding step.

## Holiday data

`data/syukujitsu.csv` is the CSV the Cabinet Office publishes (https://www8.cao.go.jp/chosei/shukujitsu/syukujitsu.csv, Shift_JIS, Last-Modified 2026-02-02T00:30:17Z). It has 1,067 rows from 1955-01-01 to 2027-11-23. Of these, 116 are "休日", 2 are "休日（祝日扱い）", and 4 are days a special law made holidays (結婚の儀 ×2, 大喪の礼, 即位礼正殿の儀).

`scripts/gen_holidays.py` turns this CSV into per-year tables and writes them to `Ritsuryo/Holiday/Data/Generated.lean`. The build therefore needs no network access.

The `Holiday data` workflow downloads the CSV again every month and runs `make check` and `nix build` on it. If the CSV changed, the workflow opens a pull request.

## Speed and binary size

The released `ritsuryo` is one 3.4 MB executable (x86_64-linux). The Lean runtime, GMP, and libuv are inside this file, and the only other thing it needs is the C library.

A run finishes in about 6 ms and uses at most about 10 MiB of memory. For example, calling `income-tax compute-tax` 10,000 times in a row finishes in about 64 s.

| Command | Time |
|---|---|
| `--version` | 4.5 ms ± 1.3 ms |
| `income-tax compute-tax` | 6.4 ms ± 1.2 ms |
| `deadline compute-appeal-deadline` (rolls over 6 days) | 6.2 ms ± 1.5 ms |
| `delinquency-tax compute-tax` (290 days) | 5.9 ms ± 1.3 ms |
| `holiday list-holidays --output table` | 6.3 ms ± 1.2 ms |

These were measured by running the v0.5.0 x86_64-linux release under `hyperfine -N --warmup 20 --runs 300` on NixOS (14 hardware threads). Peak memory, measured with `time -f %M`, is 8.4〜10.5 MiB.

The measurements used to decide how to build (binary size by import style, the difference between toolchains, the time the holiday check takes, and build time) are in `docs/measurements.md`.

## How releases are built

The `Release` workflow makes the GitHub releases. It runs only when dispatched on `master`:

```console
$ gh workflow run release.yml --ref master -f version_bump=patch
```

`version_bump` is `patch`, `minor`, or `major`. One run raises the version in `lakefile.toml`, `Main.lean`, `flake.nix`, and the install example in `README.md` and `README-ja.md`, checks that `ritsuryo --version` prints it, pushes the version commit to `master` together with the annotated tag `v<version>`, builds the CLI from the tag with the upstream toolchain on GitHub-hosted runners (x86_64-linux, aarch64-linux, aarch64-darwin), runs the library and CLI tests, and attaches the built archives to a new release. The version on `master` is always the latest released one. If a job after the tag push fails, use "Re-run failed jobs" on the same run.

## Layout

```
Ritsuryo/
  Law.lean, Basis.lean, Audit.lean   statutes and e-Gov IDs, @[ritsuryo_basis], report and audit
  Calendar/                          Date, day numbers, weekday, CAL proofs
  Period/
    Spec/                            民法 138〜143 条, 142 条, 民事訴訟法 95 条, 国税通則法 10 条
    HolidayClass.lean, Impl.lean, Age.lean, Rollover.lean
    Presets.lean                     控訴, 上告, 即時抗告, the 所得税 return deadline
    Proofs/                          PER, AGE, ROL proofs
  Holiday/
    Spec.lean, Proofs.lean           祝日法 2 条 and 3 条, HOL proofs
    Data.lean, Data/Generated.lean   CSV tables
    Lookup.lean, Check.lean          lookup, era-aware derivation, HOL-C1
    Article2.lean, Article2Check.lean  2 条 rules by period in force, HOL-C2
    Provision.lean, ProvisionCheck.lean  the provision behind each CSV row, HOL-C3
  Tax/
    Rounding.lean, Progressive.lean  国税通則法 118 and 119 条, bracket tables
    Income.lean, Inheritance.lean    所得税法 89 条, 相続税法 15 and 16 条, and 民法 900 条
    Consumption.lean                 消費税法 29 条, 施行令 70 条の 10
    Delinquency.lean, Penalty.lean   延滞税 and 利子税, 加算税
    Proofs/                          TAX, RND, CON, DEL, PEN, INH proofs
  Experiments/                       the Experiments library, not imported by Ritsuryo
    BasicDeduction2025.lean          2025 resident basic deduction experiment
    LegalText/                       encoded statute fixtures and read-as rewrite proofs
  Cli/                               JSON, argument parsing, rendering, command tables
Main.lean                            the ritsuryo CLI
BasisReport.lean                     lake exe basis-report
TaxCliffs.lean                       lake exe tax-cliffs
Tests/, TestMain.lean                lake test
audit/                               make audit, mutation audit with leanassay
scripts/                             CSV generator, lint, CLI tests
  gen_read_as.py                     generate and check Ritsuryo/Experiments/LegalText/Data.lean
  test_tax_cliffs.py                 verify lake exe tax-cliffs output
data/                                the Cabinet Office CSV
  read-as-cases.json                 source fixtures for the literal read-as experiment
docs/                                basis.md (generated), interpretation.md, measurements.md
```

## Paper

The paper [Machine-Checked Japanese Statutory Period and Tax Computations in Lean 4](https://aixiv.online/abs/2611.00464) (aiXiv:2611.00464) describes release v0.5.0: the specs and implementations, the proved properties, and the readings of the provisions. To cite it:

```bibtex
@misc{yamashita2026ritsuryo,
  author = {Naoya Yamashita},
  title = {Machine-Checked Japanese Statutory Period and Tax Computations in Lean 4},
  year = {2026},
  howpublished = {aiXiv:2611.00464},
  url = {https://aixiv.online/abs/2611.00464}
}
```

## License

Apache-2.0
