"""ビルドした ritsuryo の CLI を実行して、出力と終了コードを確かめる。

使い方: python3 scripts/test_cli.py <ritsuryo の実行ファイルのパス>

CASES の各行は、名前、引数、期待する終了コード、出力の JSON のパス（Result.ExpiryDate など）と期待する値。
そのほか file:// の読み込み、--output text・table、help、--version を個別に確かめる。
"""

import csv
import io
import json
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "data" / "syukujitsu.csv"
BIN = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None


def holiday_last_year(csv_path=CSV_PATH):
    """祝日 CSV の最終年を返す。"""
    raw = csv_path.read_bytes()
    rows = list(csv.reader(io.StringIO(raw.decode("shift_jis"))))
    return max(int(row[0].split("/")[0]) for row in rows[1:] if row)


def build_cases(last_year):
    """祝日 CSV の最終年に合わせて CLI テストケースを組み立てる。"""
    return [
        (
            "civil month with 142 rollover",
            (
                "period compute-expiry --event-date 2026-11-02 --months 1 --rule civil "
                "--rollover-rule civil-142 --holiday-classes sunday national-holiday "
                "--assume-no-trade-custom"
            ),
            0,
            {"Result.ExpiryDate": "2026-12-02", "Steps.StartDate": "2026-11-03"},
        ),
        (
            "two weeks over the year end under 民訴 95 条",
            "period compute-expiry --event-date 2026-12-15 --weeks 2 --rollover-rule civil-procedure-95",
            0,
            {
                "Result.ExpiryDate": "2027-01-04",
                "Steps.ExpiryBeforeRollover": "2026-12-29",
            },
        ),
        (
            "national tax month",
            (
                "period compute-expiry --event-date 2026-01-30 --months 1 --rule national-tax-general "
                "--rollover-rule national-tax-10"
            ),
            0,
            {"Result.ExpiryDate": "2026-03-02", "Steps.CorrespondingDate": None},
        ),
        (
            "rollover only",
            "period compute-rollover --date 2026-05-02 --rollover-rule civil-procedure-95",
            0,
            {"Result.Date": "2026-05-07"},
        ),
        (
            "attainment date for 2/29",
            "age get-attainment-date --birth-date 2008-02-29 --age 18",
            0,
            {"Result.AttainmentDate": "2026-02-28"},
        ),
        (
            "age on the attainment date",
            "age compute-age --birth-date 2008-02-29 --as-of 2026-02-28",
            0,
            {"Result.Age": 18, "Steps.NextAttainmentDate": "2027-02-28"},
        ),
        (
            "list holidays",
            "holiday list-holidays --year 2019",
            0,
            {"Result.Year": 2019},
        ),
        (
            "check holiday",
            "holiday check-holiday --date 2027-01-02",
            0,
            {"Result.Weekday": "saturday", "Result.NationalHoliday": None},
        ),
        (
            "century leap day",
            "period compute-expiry --event-date 2000-01-30 --months 1",
            0,
            {"Result.ExpiryDate": "2000-02-29", "Steps.CorrespondingDate": None},
        ),
        (
            "month-end clamp in a non-leap century",
            "period compute-expiry --event-date 2100-01-30 --months 1",
            0,
            {"Result.ExpiryDate": "2100-02-28", "Steps.CorrespondingDate": None},
        ),
        (
            "pre-2007 holiday rules do not extend the substitute past May 5",
            "holiday check-holiday --date 2003-05-06",
            0,
            {"Result.NationalHoliday": None},
        ),
        (
            "revised holiday rules extend the substitute past May 5",
            "holiday check-holiday --date 2008-05-06",
            0,
            {"Result.NationalHoliday.Class": "substitute-holiday"},
        ),
        (
            "sandwich holiday classification",
            "holiday check-holiday --date 2026-09-22",
            0,
            {"Result.NationalHoliday.Class": "citizens-holiday"},
        ),
        ("missing command", "", 252, {}),
        ("unknown command", "tax compute-tax", 252, {}),
        (
            "unknown parameter",
            "age compute-age --birth-date 2000-01-01 --foo 1",
            252,
            {},
        ),
        ("missing required", "age compute-age --birth-date 2000-01-01", 252, {}),
        (
            "malformed date",
            "age compute-age --birth-date 2000/01/01 --as-of 2001-01-01",
            252,
            {},
        ),
        (
            "two lengths",
            "period compute-expiry --event-date 2026-01-01 --days 1 --weeks 1",
            252,
            {},
        ),
        (
            "weeks under national tax",
            "period compute-expiry --event-date 2026-01-01 --weeks 1 --rule national-tax-general",
            252,
            {},
        ),
        ("positional argument", "age compute-age 2000-01-01", 252, {}),
        (
            "income tax (NTA No.2260)",
            "income-tax compute-tax --tax-year 2026 --taxable-income 7000000",
            0,
            {"Result.IncomeTax": 974000, "Result.ReconstructionTax": 20454},
        ),
        (
            "income tax before 2015",
            "income-tax compute-tax --tax-year 2014 --taxable-income 7000000",
            254,
            {},
        ),
        (
            "inheritance tax (NTA No.4155)",
            (
                "inheritance-tax compute-total-tax --taxable-value-total 200000000 --spouse "
                "--biological-children 2"
            ),
            0,
            {"Result.TotalTax": 27000000, "Steps.BasicDeduction": 48000000},
        ),
        (
            "statutory shares",
            "inheritance-tax compute-statutory-shares --spouse --ascendants 2",
            0,
            {"Result.Denominator": 6},
        ),
        (
            "invoice tax",
            (
                "consumption-tax compute-invoice-tax --items Price=105,Rate=standard "
                "Price=105,Rate=standard Price=105,Rate=standard"
            ),
            0,
            {"Result.TotalTax": 31},
        ),
        (
            "invoice tax with a bad item",
            "consumption-tax compute-invoice-tax --items Price=105,Rate=luxury",
            252,
            {},
        ),
        (
            "delinquency tax",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 "
                "--payment-date 2026-07-31"
            ),
            0,
            {"Result.DelinquencyTax": 23600, "Steps.TwoMonthsEnd": "2026-05-16"},
        ),
        (
            "delinquency tax without the rate of the year",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 "
                "--payment-date 2027-01-10"
            ),
            254,
            {},
        ),
        (
            "delinquency tax with a given rate",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 "
                "--payment-date 2027-01-10 --special-base-rates Year=2027,Rate=1.8"
            ),
            0,
            {"Result.DelinquencyTax": 64200},
        ),
        (
            "delinquency tax before 2014 is outside the current formula",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2013-03-15 "
                "--payment-date 2013-07-31"
            ),
            254,
            {},
        ),
        (
            "delinquency tax rejects pre-2014 special base rate override",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2013-03-15 "
                "--payment-date 2013-07-31 --special-base-rates Year=2013,Rate=4.3"
            ),
            254,
            {},
        ),
        (
            "interest tax",
            "interest-tax compute-tax --tax 3000000 --from-date 2026-03-16 --to-date 2026-05-31",
            0,
            {"Result.InterestTax": 8100},
        ),
        (
            "interest tax before 2014 is outside the current formula",
            "interest-tax compute-tax --tax 3000000 --from-date 2013-03-15 --to-date 2013-05-31",
            254,
            {},
        ),
        (
            "interest tax rejects pre-2014 special base rate override",
            (
                "interest-tax compute-tax --tax 3000000 --from-date 2013-03-15 --to-date 2013-05-31 "
                "--special-base-rates Year=2013,Rate=4.3"
            ),
            254,
            {},
        ),
        (
            "delinquency tax paid early",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 "
                "--payment-date 2026-03-15"
            ),
            0,
            {"Result.DelinquencyTax": 0, "Steps.Days": 0, "Steps.Segments": []},
        ),
        (
            "delinquency tax paid on the legal deadline",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 "
                "--payment-date 2026-03-16"
            ),
            0,
            {"Result.DelinquencyTax": 0, "Steps.Days": 0, "Steps.Segments": []},
        ),
        (
            "empty interest period needs no rate",
            "interest-tax compute-tax --tax 10000 --from-date 2030-01-01 --to-date 2030-01-01",
            0,
            {"Result.InterestTax": 0, "Steps.Days": 0, "Steps.Segments": []},
        ),
        (
            "penalty tax",
            "penalty-tax compute-tax --kind underpayment --tax 1200000 --timely-tax 1000000",
            0,
            {"Result.PenaltyTax": 130000},
        ),
        (
            "fraud before notice",
            "penalty-tax compute-tax --kind no-return --timing before-notice --tax 100000 --fraud",
            252,
            {},
        ),
        (
            "appeal deadline",
            "deadline compute-appeal-deadline --served-date 2026-12-15",
            0,
            {"Result.Deadline": "2027-01-04", "Result.Invariable": True},
        ),
        (
            "income tax return deadline",
            "deadline get-income-tax-return-deadline --tax-year 2025",
            0,
            {"Result.Deadline": "2026-03-16"},
        ),
        (
            "nonexistent date",
            "age compute-age --birth-date 2001-02-29 --as-of 2002-01-01",
            254,
            {},
        ),
        (
            "non-leap century date",
            "holiday check-holiday --date 1900-02-29",
            254,
            {},
        ),
        (
            "zero day",
            "period compute-expiry --event-date 2026-01-00 --days 1",
            254,
            {},
        ),
        (
            "year outside the data",
            f"holiday list-holidays --year {last_year + 1}",
            254,
            {},
        ),
        (
            "rollover outside the data",
            f"period compute-rollover --date {last_year}-12-29 --rollover-rule civil-procedure-95",
            254,
            {},
        ),
        (
            "as-of before birth",
            "age compute-age --birth-date 2001-01-02 --as-of 2001-01-01",
            254,
            {},
        ),
        (
            "missing input file",
            "age compute-age --birth-date file:///nonexistent.txt --as-of 2026-01-01",
            255,
            {},
        ),
    ]


CASES = build_cases(holiday_last_year())


def run(args, cwd=None):
    """CLI を引数 args で実行し、標準出力・標準エラー・終了コードを返す。"""
    return subprocess.run(
        [str(BIN), *args], capture_output=True, text=True, cwd=cwd, check=False
    )


def lookup(obj, path):
    """出力の JSON から、ドットでつないだキーのパスの値を取る。"""
    for key in path.split("."):
        obj = obj[key]
    return obj


def check_input_and_describe(tmp):
    """Exercise inline and file inputs, detailed errors, and the command description."""
    invoice_args = ["consumption-tax", "compute-invoice-tax", "--items"]
    interest_args = ["interest-tax", "compute-tax", "--tax", "3000000"]
    items = r' [{"Price":1000,"Rate":"\u0073tandard"},{"Price":540,"Rate":"reduced"}]'
    (tmp / "items.json").write_text(items, encoding="utf-8")
    (tmp / "bad-items.json").write_text(
        '[{"Price":1000,"Price":540,"Rate":"standard"}]', encoding="utf-8"
    )
    expected_invoice = {"Result.TotalTax": 143}
    results = [
        ("inline invoice JSON", [*invoice_args, items], expected_invoice),
        ("file invoice JSON", [*invoice_args, "file://items.json"], expected_invoice),
        (
            "inline enum list",
            [
                "holiday",
                "check-holiday",
                "--date",
                "2026-11-21",
                "--holiday-classes",
                '["saturday"]',
            ],
            {
                "Result.Rules": [
                    {"RolloverRule": rule, "IsHoliday": True}
                    for rule in ["civil-142", "civil-procedure-95", "national-tax-10"]
                ]
            },
        ),
        (
            "effective override",
            [
                *interest_args,
                "--from-date",
                "2026-03-16",
                "--to-date",
                "2026-05-31",
                "--special-base-rates",
                '[{"Year":2026,"Rate":"2.0"}]',
            ],
            {"Result.InterestTax": 9300},
        ),
        (
            "describe without required calculation inputs",
            ["consumption-tax", "compute-invoice-tax", "--describe"],
            {
                "Command": "consumption-tax",
                "Subcommand": "compute-invoice-tax",
                "OutputExample.SchemaVersion": "1",
            },
        ),
    ]
    rejected = [
        (
            "duplicate shorthand field",
            [*invoice_args, "Price=105,Price=110,Rate=standard"],
            ("--items", "1 番目", "Price"),
        ),
        (
            "duplicate file JSON field",
            [*invoice_args, "file://bad-items.json"],
            ("--items", "1 番目", "Price"),
        ),
        (
            "unknown field in second item",
            [
                *invoice_args,
                '[{"Price":1,"Rate":"standard"},{"Cost":1,"Rate":"standard"}]',
            ],
            ("--items", "2 番目", "Cost"),
        ),
        (
            "missing field in second item",
            [*invoice_args, '[{"Price":1,"Rate":"standard"},{"Price":1}]'],
            ("--items", "2 番目", "Rate"),
        ),
        (
            "leading zero",
            [*invoice_args, '[{"Price":01,"Rate":"standard"}]'],
            ("--items", "leading zeros"),
        ),
        (
            "JSON fractional amount",
            [*invoice_args, '[{"Price":1.5,"Rate":"standard"}]'],
            ("--items", "only integers"),
        ),
        (
            "unescaped JSON newline",
            [*invoice_args, '[{"Price":1,"Rate":"stan\ndard"}]'],
            ("--items", "unescaped control character"),
        ),
        (
            "unpaired low surrogate",
            [*invoice_args, r'[{"Price":1,"Rate":"\uDC00"}]'],
            ("--items", "unpaired low surrogate"),
        ),
        (
            "duplicate override year",
            [
                *interest_args,
                "--from-date",
                "2026-03-16",
                "--to-date",
                "2026-05-31",
                "--special-base-rates",
                "Year=2026,Rate=1.8",
                "Year=2026,Rate=2.0",
            ],
            ("--special-base-rates", "Year 2026"),
        ),
        (
            "reversed interest period",
            [*interest_args, "--from-date", "2026-05-31", "--to-date", "2026-03-16"],
            ("--to-date", "--from-date"),
        ),
        (
            "describe rejects calculation inputs without opening files",
            [
                "consumption-tax",
                "compute-invoice-tax",
                "--describe",
                "--items",
                "file://absent.json",
            ],
            ("--describe", "計算パラメータ"),
        ),
        (
            "describe requires a command and subcommand",
            ["consumption-tax", "--describe"],
            ("--describe", "サブコマンド"),
        ),
        (
            "describe always emits JSON",
            [
                "consumption-tax",
                "compute-invoice-tax",
                "--describe",
                "--output",
                "table",
            ],
            ("--describe", "JSON"),
        ),
    ]
    failures = []
    for name, args, expect in results:
        p = run(args, cwd=tmp)
        if p.returncode != 0 or p.stderr:
            failures.append(f"{name}: exit {p.returncode}: {p.stderr.strip()}")
            continue
        try:
            out = json.loads(p.stdout)
            assert out["SchemaVersion"] == "1"
            assert all(lookup(out, path) == value for path, value in expect.items())
            if name == "effective override":
                rows = lookup(out, "Data.SpecialBaseRates.Years")
                assert [r["Rate"] for r in rows if r["Year"] == 2026] == ["2.0%"]
            if name == "describe without required calculation inputs":
                param = next(p for p in out["Parameters"] if p["Name"] == "items")
                assert param["Key"] == "Items" and param["Required"] is True
                assert param["Type"] == {
                    "Kind": "structure-list",
                    "Fields": [
                        {"Name": "Price", "Type": {"Kind": "natural"}},
                        {
                            "Name": "Rate",
                            "Type": {"Kind": "enum", "Values": ["standard", "reduced"]},
                        },
                    ],
                }
        except (AssertionError, ValueError, KeyError, StopIteration):
            failures.append(f"{name}: unexpected output {p.stdout.strip()}")
    for name, args, messages in rejected:
        p = run(args, cwd=tmp)
        if p.returncode != 252 or p.stdout or not all(m in p.stderr for m in messages):
            failures.append(f"{name}: exit {p.returncode}: {p.stderr.strip()}")
    return len(results) + len(rejected), failures


def main():
    """すべてのケースを実行して結果を出し、失敗があれば 1 を返す。"""
    if BIN is None:
        sys.exit("usage: test_cli.py <path to ritsuryo>")
    failures = []
    for name, cmd, code, expect in CASES:
        p = run(cmd.split())
        if p.returncode != code:
            failures.append(
                f"{name}: exit {p.returncode}, expected {code}: {p.stderr.strip()}"
            )
            continue
        if expect:
            out = json.loads(p.stdout)
            for path, value in expect.items():
                if lookup(out, path) != value:
                    failures.append(
                        f"{name}: {path} = {lookup(out, path)!r}, expected {value!r}"
                    )
            if out.get("SchemaVersion") != "1":
                failures.append(f"{name}: SchemaVersion missing")
    with tempfile.TemporaryDirectory() as tmp:
        tmp = pathlib.Path(tmp)
        (tmp / "bd.txt").write_text("2000-01-01\n", encoding="utf-8")
        checks = [
            (
                "file:// value",
                [
                    "age",
                    "get-attainment-date",
                    "--birth-date",
                    "file://bd.txt",
                    "--age",
                    "20",
                ],
                "2019-12-31",
            ),
        ]
        for name, args, value in checks:
            p = run(args, cwd=tmp)
            if p.returncode != 0:
                failures.append(f"{name}: exit {p.returncode}: {p.stderr.strip()}")
            elif json.loads(p.stdout)["Result"]["AttainmentDate"] != value:
                failures.append(f"{name}: unexpected {p.stdout}")
        input_checks, input_failures = check_input_and_describe(tmp)
        failures.extend(input_failures)
        next_year = holiday_last_year() + 1
        csv_file = tmp / "syukujitsu.csv"
        csv_file.write_bytes(
            (
                f"国民の祝日・休日月日,国民の祝日・休日名称\n{next_year}/1/1,元日\n"
            ).encode("shift_jis")
        )
        derived = holiday_last_year(csv_file)
        if derived != next_year:
            failures.append(f"holiday_last_year: got {derived}, expected {next_year}")
        next_cases = {name: cmd for name, cmd, _, _ in build_cases(derived)}
        if next_cases["year outside the data"] != (
            f"holiday list-holidays --year {next_year + 1}"
        ):
            failures.append("year outside the data does not follow last_year")
        if next_cases["rollover outside the data"] != (
            f"period compute-rollover --date {next_year}-12-29 "
            "--rollover-rule civil-procedure-95"
        ):
            failures.append("rollover outside the data does not follow last_year")
    text = run(
        [
            "age",
            "get-attainment-date",
            "--birth-date",
            "2008-02-29",
            "--age",
            "18",
            "--output",
            "text",
        ]
    )
    if text.stdout.splitlines()[0] != "RESULT\t2026-02-28":
        failures.append(f"text output starts with {text.stdout.splitlines()[0]!r}")
    text = run(
        [
            "age",
            "compute-age",
            "--birth-date",
            "2008-02-29",
            "--as-of",
            "2026-02-28",
            "--output",
            "text",
        ]
    )
    if "RESULT\t18" not in text.stdout:
        failures.append(f"text output: {text.stdout!r}")
    table = run(["holiday", "list-holidays", "--year", "2026", "--output", "table"])
    if "ListHolidays" not in table.stdout or "substitute-holiday" not in table.stdout:
        failures.append("table output")
    for path in [
        ["help"],
        ["period", "help"],
        ["period", "compute-expiry", "help"],
        ["--version"],
    ]:
        p = run(path)
        if p.returncode != 0 or not p.stdout:
            failures.append(f"{' '.join(path)}: exit {p.returncode}")
    total = len(CASES) + len(checks) + input_checks + 10
    for f in failures:
        print(f"  FAIL {f}", file=sys.stderr)
    print(f"cli: {total - len(failures)} passed, {len(failures)} failed")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
