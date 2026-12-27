# ritsuryo CLI Reference & Examples

Every calculation subcommand prints a JSON object with `Result`, `Steps`, `Basis`, `Assumptions`, `Data`, and `SchemaVersion`.

## Grammar

The CLI arguments follow the AWS CLI grammar:

```console
$ ritsuryo [global options] <command> <subcommand> [--parameter value ...]
```

- Parameters are `--kebab-case`. Booleans are `--flag` / `--no-flag`, and lists are space-separated.
- Booleans take no value, and `--name=value` is not accepted; separate the name and the value with a space.
- A value starting with `file://` is read from that file, up to 1 MiB. Only regular files and `file:///dev/stdin` are read. `--no-file-uri`, or the environment variable `RITSURYO_NO_FILE_URI=1`, rejects such values; use it when the arguments come from someone else.
- A parameter that the computation wouldn't use is an error when it is passed, such as `--holiday-classes` without `--rollover-rule civil-142`.
- List parameters accept separate shell arguments, a single quoted JSON array, or a JSON array read from `file://`. For structure lists, use shorthand such as `--items Price=1000,Rate=standard Price=540,Rate=reduced` or an array of JSON objects. Each object must contain each declared field exactly once. JSON numbers must be integers; pass fractions such as `"1.8"` as strings for decimal parameters.
- `help` works at every level: `ritsuryo help`, `ritsuryo period help`, `ritsuryo period compute-expiry help`. `--help` and `-h` do the same. `help` and `--version` accept no other option.

## Subcommands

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

## Describe a subcommand

Use `--describe` to inspect a subcommand without providing its calculation inputs or running it:

```console
$ ritsuryo consumption-tax compute-invoice-tax --describe | jq .Parameters
```

The JSON output includes command names, parameter names and PascalCase keys, required flags, types, an illustrative `OutputExample`, and constraint fields (`Default`, `Minimum`, `AppliesWhen`, `OneOf`):

```console
$ ritsuryo period compute-expiry --describe | jq -c '.OneOf, (.Parameters[] | select(.Name == "weeks") | {Minimum, AppliesWhen})'
[["days","weeks","months","years"]]
{"Minimum":1,"AppliesWhen":[{"Parameter":"rule","Values":["civil"]}]}
```

## Output Schema

The CLI prints a JSON object whose keys are PascalCase:

- `Result`: the result of the computation.
- `Steps`: intermediate values (start date, corresponding day, last day before rollover, skipped days, tax per bracket).
- `Basis`: statute, provision, and e-Gov law ID behind the result (`LawId` is empty for the special laws of 1959, 1989, 1990, and 1993).
- `Assumptions`: readings and inputs the result depends on.
- `Data`: `HolidayCsv` when holidays were used, `SpecialBaseRates` for `delinquency-tax` and `interest-tax`, and `{}` otherwise.
- `SchemaVersion`.

For `--special-base-rates`, provide at most one override per year. For `interest-tax`, equal start and end dates produce a zero-day period. For `delinquency-tax`, a payment on or before the 法定納期限 gives 0 yen.

`--output` picks the format from `json` (default), `text` (tab-separated), and `table`. Errors go to stderr in Japanese with prefix `ritsuryo: error: `.

## Exit Codes

| Code | Meaning |
|---|---|
| 0 | Success |
| 252 | Command or parameter error (including invalid combinations, unused parameters, zero length/age, or disabled `file://`) |
| 254 | Input outside coverage (nonexistent date, year outside holiday data or 0001..9999, reversed dates, > 1,000 heirs, tax year outside 2015..2047, delinquency/interest before 2014, year without 特例基準割合) |
| 255 | Other failure (unreadable/non-regular file or > 1 MiB) |

Dates before 1873-01-01 are proleptic Gregorian; tax years 2028 to 2047 use 2027 rates (both noted in `Assumptions`).

## Examples

### 所得税

```console
$ ritsuryo income-tax compute-tax --tax-year 2026 --taxable-income 7000000 | jq .Result
{
  "IncomeTax": 974000,
  "ReconstructionTax": 20454,
  "DefenseTax": 0,
  "Total": 994454,
  "Payable": 994400
}
$ ritsuryo income-tax compute-tax --tax-year 2027 --taxable-income 7000000 | jq .Result
{
  "IncomeTax": 974000,
  "ReconstructionTax": 10714,
  "DefenseTax": 9740,
  "Total": 994454,
  "Payable": 994400
}
```

### 相続税

```console
$ ritsuryo inheritance-tax compute-total-tax --taxable-value-total 200000000 --spouse --biological-children 2 | jq '{Result, BasicDeduction: .Steps.BasicDeduction, TaxableEstate: .Steps.TaxableEstate}'
{
  "Result": {
    "TotalTax": 27000000
  },
  "BasicDeduction": 48000000,
  "TaxableEstate": 152000000
}
$ ritsuryo inheritance-tax compute-statutory-shares --spouse --full-siblings 2 --half-siblings 1 | jq -r '.Result.Shares[] | [.Heir, .Share] | @tsv'
spouse	3/4
full-sibling	1/10
full-sibling	1/10
half-sibling	1/20
```

### 消費税 & `file://` input

```console
$ ritsuryo consumption-tax compute-invoice-tax --items Price=1000,Rate=standard Price=540,Rate=reduced --rounding half-up | jq .Result
{
  "Taxes": [
    {"Rate": "standard", "RatePercent": 10, "PriceTotal": 1000, "Tax": 100},
    {"Rate": "reduced", "RatePercent": 8, "PriceTotal": 540, "Tax": 43}
  ],
  "TotalTax": 143
}
$ cat items.json
[{"Price": 1000, "Rate": "standard"}, {"Price": 540, "Rate": "reduced"}]
$ ritsuryo consumption-tax compute-invoice-tax --items file://items.json --rounding half-up | jq .Result.TotalTax
143
```

### 延滞税, 利子税, and 加算税

```console
$ ritsuryo delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 --payment-date 2026-07-31 | jq .Result
{"DelinquencyTax": 23600}
$ ritsuryo interest-tax compute-tax --tax 1000000 --from-date 2026-03-16 --to-date 2026-06-15 | jq .Result
{"InterestTax": 3200}
$ ritsuryo penalty-tax compute-tax --kind no-return --tax 4000000 | jq .Result
{"PenaltyTax": 875000}
```

### Periods, deadlines, age, and holidays

```console
$ ritsuryo deadline compute-appeal-deadline --served-date 2026-12-15 | jq '{Result, RolledOver: [.Steps.RolledOverDays[].Date]}'
$ ritsuryo period compute-expiry --event-date 2026-01-31 --months 1 | jq .Result
{"ExpiryDate": "2026-02-28"}
$ ritsuryo deadline get-income-tax-return-deadline --tax-year 2026 | jq .Result
{"Deadline": "2027-03-15"}
$ ritsuryo age get-attainment-date --birth-date 2008-02-29 --age 18 | jq .Result
{"AttainmentDate": "2026-02-28"}
$ ritsuryo holiday list-holidays --year 2027 | jq -r '.Result.Holidays[] | [.Date, .Name, .Class, .Article] | @tsv'
```
