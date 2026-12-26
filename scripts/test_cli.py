"""ビルドした ritsuryo の CLI を実行して、出力と終了コードを確かめる。

使い方: python3 scripts/test_cli.py <ritsuryo の実行ファイルのパス>

CASES の各行は、名前、引数、期待する終了コード、出力の JSON のパス（Result.ExpiryDate など）と期待する値。
そのほか file:// と file:///dev/stdin の読み込み、--debug、--no-*、--describe、--output text と table、
help、--version、使われないオプション、入力の範囲、特別の法律による休日を個別に確かめる。
"""

import csv
import io
import json
import os
import pathlib
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "data" / "syukujitsu.csv"
BIN = pathlib.Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else None
ERROR_PREFIX = "ritsuryo: error:"


class Harness:
    """実行したテスト件数と失敗一覧を自動計数する。"""

    def __init__(self) -> None:
        self.passed = 0
        self.failures: list[str] = []

    def record(self, name: str, ok: bool, detail: str = "") -> None:
        if ok:
            self.passed += 1
        else:
            self.failures.append(f"{name}: {detail}" if detail else name)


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
            "civil 142 negated --no-assume-no-trade-custom disables rollover",
            (
                "period compute-expiry --event-date 2026-10-31 --days 1 --rule civil "
                "--rollover-rule civil-142 --assume-no-trade-custom --no-assume-no-trade-custom"
            ),
            0,
            {"Result.ExpiryDate": "2026-11-01"},
        ),
        (
            "civil 142 deduplicates repeated --holiday-classes values",
            (
                "period compute-expiry --event-date 2026-10-31 --days 1 --rule civil "
                "--rollover-rule civil-142 --holiday-classes sunday saturday sunday "
                "--assume-no-trade-custom"
            ),
            0,
            {
                "Result.ExpiryDate": "2026-11-02",
                "Assumptions": [
                    "期間は午前零時から始まらないものとして初日を算入しない（民法第140条本文）",
                    "末日が sunday, saturday に当たる日に取引をしない慣習があるものとする（民法第142条）",
                    "繰り下げた日がまた休日に当たるときは、休日でない日まで繰り下げる",
                ],
            },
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
            "national tax rollover with --no-new-year-general-holiday keeps Jan 2 weekday",
            (
                "period compute-rollover --date 2026-01-02 --rollover-rule national-tax-10 "
                "--no-new-year-general-holiday"
            ),
            0,
            {"Result.Date": "2026-01-02"},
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
        (
            "negated flag rejects value",
            "inheritance-tax compute-statutory-shares --no-spouse 1 --biological-children 1",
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
            "statutory shares with --no-spouse overrides --spouse",
            "inheritance-tax compute-statutory-shares --spouse --no-spouse --biological-children 2",
            0,
            {"Result.Denominator": 2, "Steps.Rank": "children"},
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
            {
                "Result.Deadline": "2027-01-04",
                "Result.Period": "控訴期間",
                "Result.Invariable": True,
            },
        ),
        (
            "final appeal deadline",
            "deadline compute-final-appeal-deadline --served-date 2026-12-15",
            0,
            {
                "Result.Deadline": "2027-01-04",
                "Result.Period": "上告期間",
                "Result.Invariable": True,
            },
        ),
        (
            "immediate appeal deadline",
            "deadline compute-immediate-appeal-deadline --notified-date 2026-04-25",
            0,
            {
                "Result.Deadline": "2026-05-07",
                "Result.Period": "即時抗告期間",
                "Result.Invariable": True,
            },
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
            "reversed interest period",
            "interest-tax compute-tax --tax 3000000 --from-date 2026-05-31 --to-date 2026-03-16",
            254,
            {},
        ),
        (
            "due date before the legal due date",
            (
                "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 "
                "--due-date 2026-03-15 --payment-date 2026-07-31"
            ),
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


def run(args, cwd=None, stdin_text=None, env=None):
    """CLI を引数 args で実行し、標準出力、標準エラー、終了コードを返す。"""
    return subprocess.run(
        [str(BIN), *args],
        input=stdin_text,
        capture_output=True,
        text=True,
        cwd=cwd,
        check=False,
        timeout=60,
        env={**os.environ, **env} if env else None,
    )


def lookup(obj, path):
    """出力の JSON から、ドットでつないだキーのパスの値を取る。"""
    for key in path.split("."):
        obj = obj[key]
    return obj


def check_error_output(p, expected_code):
    """異常系の終了コード、stdout が空であること、stderr の接頭辞を検証する。"""
    if p.returncode != expected_code:
        return (
            False,
            f"exit {p.returncode}, expected {expected_code}: {p.stderr.strip()}",
        )
    if p.stdout != "":
        return False, f"non-empty stdout on error: {p.stdout!r}"
    if not p.stderr.startswith(ERROR_PREFIX):
        return False, f"stderr missing {ERROR_PREFIX!r}: {p.stderr!r}"
    return True, ""


def check_input_and_describe(h: Harness, tmp: pathlib.Path) -> None:
    """インライン JSON、file://、file:///dev/stdin、詳細エラー、--describe を検証する。"""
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
            "describe consumption-tax Data is empty",
            ["consumption-tax", "compute-invoice-tax", "--describe"],
            {
                "Command": "consumption-tax",
                "Subcommand": "compute-invoice-tax",
                "OutputExample.SchemaVersion": "1",
                "OutputExample.Data": {},
            },
        ),
        (
            "describe income-tax Data is empty",
            ["income-tax", "compute-tax", "--describe"],
            {"OutputExample.Data": {}},
        ),
        (
            "describe age Data is empty",
            ["age", "compute-age", "--describe"],
            {"OutputExample.Data": {}},
        ),
        (
            "describe penalty-tax Data is empty",
            ["penalty-tax", "compute-tax", "--describe"],
            {"OutputExample.Data": {}},
        ),
        (
            "describe holiday includes HolidayCsv",
            ["holiday", "list-holidays", "--describe"],
            {"OutputExample.Data.HolidayCsv.FirstYear": 0},
        ),
        (
            "describe period includes HolidayCsv",
            ["period", "compute-expiry", "--describe"],
            {"OutputExample.Data.HolidayCsv.LastYear": 0},
        ),
        (
            "describe deadline includes HolidayCsv",
            ["deadline", "compute-appeal-deadline", "--describe"],
            {"OutputExample.Data.HolidayCsv.Source": ""},
        ),
        (
            "describe delinquency-tax includes SpecialBaseRates",
            ["delinquency-tax", "compute-tax", "--describe"],
            {"OutputExample.Data.SpecialBaseRates.Source": ""},
        ),
        (
            "describe interest-tax includes SpecialBaseRates",
            ["interest-tax", "compute-tax", "--describe"],
            {"OutputExample.Data.SpecialBaseRates.Source": ""},
        ),
    ]
    deep_json = "[" * 100 + "]" * 100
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
            "deeply nested JSON rejected before stack overflow",
            [*invoice_args, deep_json],
            ("--items", "maximum JSON nesting depth exceeded"),
        ),
        (
            "empty enumList JSON array rejected",
            [
                "holiday",
                "check-holiday",
                "--date",
                "2026-11-21",
                "--holiday-classes",
                "[]",
            ],
            ("--holiday-classes", "値がない"),
        ),
        (
            "empty structList JSON array rejected",
            [*invoice_args, "[]"],
            ("--items", "値がない"),
        ),
        (
            "empty file:// path rejected with usage error",
            ["age", "get-attainment-date", "--birth-date", "file://", "--age", "18"],
            ("file://", "パスがない"),
        ),
        (
            "underscore in nat rejected",
            [
                "income-tax",
                "compute-tax",
                "--tax-year",
                "2026",
                "--taxable-income",
                "1_000_000",
            ],
            ("--taxable-income", "0 以上の整数"),
        ),
        (
            "leading plus in nat rejected",
            ["age", "get-attainment-date", "--birth-date", "2008-02-29", "--age", "+5"],
            ("--age", "1 以上の整数"),
        ),
        (
            "fullwidth digits in nat rejected",
            [
                "age",
                "get-attainment-date",
                "--birth-date",
                "2008-02-29",
                "--age",
                "１８",
            ],
            ("--age", "1 以上の整数"),
        ),
        (
            "underscore in shorthand nat field rejected",
            [*invoice_args, "Price=1_000,Rate=standard"],
            ("--items", "Price"),
        ),
        (
            "unknown option before command diagnosed explicitly",
            [
                "--foo",
                "period",
                "compute-expiry",
                "--event-date",
                "2026-01-01",
                "--days",
                "1",
            ],
            ("不明なオプション --foo",),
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
            "penalty repeated error has no CLI flag leak",
            [
                "penalty-tax",
                "compute-tax",
                "--kind",
                "underpayment",
                "--tax",
                "100000",
                "--repeated",
            ],
            ("重加算税のときだけ使える",),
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
    for name, args, expect in results:
        p = run(args, cwd=tmp)
        if p.returncode != 0 or p.stderr:
            h.record(name, False, f"exit {p.returncode}: {p.stderr.strip()}")
            continue
        try:
            out = json.loads(p.stdout)
            if out["SchemaVersion"] != "1":
                raise AssertionError("SchemaVersion")
            for path, value in expect.items():
                if lookup(out, path) != value:
                    raise AssertionError(path)
            if name == "effective override":
                rows = lookup(out, "Data.SpecialBaseRates.Years")
                if [r["Rate"] for r in rows if r["Year"] == 2026] != ["2.0%"]:
                    raise AssertionError("2026 rate")
            if name == "describe consumption-tax Data is empty":
                param = next(x for x in out["Parameters"] if x["Name"] == "items")
                if param["Key"] != "Items" or param["Required"] is not True:
                    raise AssertionError("items metadata")
                if param["Type"] != {
                    "Kind": "structure-list",
                    "Fields": [
                        {"Name": "Price", "Type": {"Kind": "natural"}},
                        {
                            "Name": "Rate",
                            "Type": {"Kind": "enum", "Values": ["standard", "reduced"]},
                        },
                    ],
                }:
                    raise AssertionError("items type")
            h.record(name, True)
        except AssertionError as e:
            h.record(name, False, f"unexpected {e} in {p.stdout.strip()!r}")
        except (
            ValueError,
            KeyError,
            IndexError,
            TypeError,
            StopIteration,
        ):
            h.record(name, False, f"unexpected output {p.stdout.strip()!r}")

    for name, args, messages in rejected:
        p = run(args, cwd=tmp)
        ok, detail = check_error_output(p, 252)
        if not ok:
            h.record(name, False, detail)
            continue
        if not all(m in p.stderr for m in messages):
            h.record(
                name, False, f"missing expected text in stderr: {p.stderr.strip()}"
            )
            continue
        if (
            name == "penalty repeated error has no CLI flag leak"
            and "--fraud" in p.stderr
        ):
            h.record(
                name, False, f"CLI flag leaked in library error: {p.stderr.strip()}"
            )
            continue
        h.record(name, True)

    # Pipe via file:///dev/stdin
    stdin_ok = run(
        [*invoice_args, "file:///dev/stdin", "--rounding", "half-up"],
        cwd=tmp,
        stdin_text=items,
    )
    try:
        parsed_stdin = json.loads(stdin_ok.stdout) if stdin_ok.returncode == 0 else {}
        h.record(
            "file:///dev/stdin piped JSON",
            stdin_ok.returncode == 0
            and stdin_ok.stderr == ""
            and lookup(parsed_stdin, "Result.TotalTax") == 143,
            f"exit {stdin_ok.returncode}, stderr={stdin_ok.stderr!r}",
        )
    except (ValueError, KeyError, TypeError) as exc:
        h.record("file:///dev/stdin piped JSON", False, str(exc))

    stdin_twice = run(
        [
            "age",
            "compute-age",
            "--birth-date",
            "file:///dev/stdin",
            "--as-of",
            "file:///dev/stdin",
        ],
        cwd=tmp,
        stdin_text="2000-01-01\n",
    )
    ok_twice, detail_twice = check_error_output(stdin_twice, 252)
    h.record(
        "file:///dev/stdin rejected when used twice",
        ok_twice and "file:///dev/stdin" in stdin_twice.stderr,
        detail_twice or stdin_twice.stderr.strip(),
    )


def check_formats_debug_and_help(h: Harness) -> None:
    """--debug、--output text と table、help、--version を検証する。"""
    dbg = run(
        [
            "age",
            "get-attainment-date",
            "--birth-date",
            "2008-02-29",
            "--age",
            "18",
            "--debug",
        ]
    )
    try:
        dbg_out = json.loads(dbg.stdout)
        h.record(
            "--debug writes parsed args to stderr and JSON to stdout",
            dbg.returncode == 0
            and lookup(dbg_out, "Result.AttainmentDate") == "2026-02-28"
            and "BirthDate" in dbg.stderr
            and "2008-02-29" in dbg.stderr,
            f"exit {dbg.returncode}, stderr={dbg.stderr!r}",
        )
    except (ValueError, KeyError, TypeError) as exc:
        h.record(
            "--debug writes parsed args to stderr and JSON to stdout", False, str(exc)
        )

    text1 = run(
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
    lines1 = text1.stdout.splitlines()
    h.record(
        "age get-attainment-date --output text",
        text1.returncode == 0
        and text1.stderr == ""
        and bool(lines1)
        and lines1[0] == "RESULT\t2026-02-28",
        f"got {text1.stdout!r}",
    )

    text2 = run(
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
    h.record(
        "age compute-age --output text",
        text2.returncode == 0 and text2.stderr == "" and "RESULT\t18" in text2.stdout,
        f"got {text2.stdout!r}",
    )

    table_hol = run(["holiday", "list-holidays", "--year", "2026", "--output", "table"])
    h.record(
        "holiday list-holidays --output table",
        table_hol.returncode == 0
        and table_hol.stderr == ""
        and "ListHolidays" in table_hol.stdout
        and "substitute-holiday" in table_hol.stdout,
        f"exit {table_hol.returncode}",
    )

    complex_outputs = [
        (
            "delinquency-tax",
            [
                "delinquency-tax",
                "compute-tax",
                "--tax",
                "1000000",
                "--legal-due-date",
                "2026-03-16",
                "--payment-date",
                "2026-07-31",
            ],
            "23600",
            "within-two-months",
        ),
        (
            "inheritance-tax",
            [
                "inheritance-tax",
                "compute-total-tax",
                "--taxable-value-total",
                "200000000",
                "--spouse",
                "--biological-children",
                "2",
            ],
            "27000000",
            "spouse",
        ),
        (
            "consumption-tax",
            [
                "consumption-tax",
                "compute-invoice-tax",
                "--items",
                "Price=1000,Rate=standard",
                "Price=540,Rate=reduced",
            ],
            "143",
            "standard",
        ),
    ]
    for label, base_args, num_token, str_token in complex_outputs:
        for fmt in ("table", "text"):
            p = run([*base_args, "--output", fmt])
            h.record(
                f"{label} --output {fmt}",
                p.returncode == 0
                and p.stderr == ""
                and num_token in p.stdout
                and str_token in p.stdout,
                f"exit {p.returncode}, stdout={p.stdout[:120]!r}",
            )

    for path in [
        ["help"],
        ["period", "help"],
        ["period", "compute-expiry", "help"],
        ["--version"],
    ]:
        p = run(path)
        h.record(
            f"{' '.join(path)} exits 0",
            p.returncode == 0 and p.stderr == "" and bool(p.stdout.strip()),
            f"exit {p.returncode}",
        )


def expect_error(h: Harness, name, command, code, messages=(), **kwargs) -> None:
    """コマンドが終了コード code で失敗し、標準エラーに messages を含むことを記録する。"""
    p = run(command.split(), **kwargs)
    ok, detail = check_error_output(p, code)
    if ok and not all(m in p.stderr for m in messages):
        ok, detail = False, f"missing {messages} in stderr: {p.stderr.strip()}"
    h.record(name, ok, detail)


def expect_json(h: Harness, name, command, predicate) -> None:
    """コマンドが成功し、出力の JSON が predicate を満たすことを記録する。"""
    p = run(command.split())
    try:
        ok = p.returncode == 0 and p.stderr == "" and predicate(json.loads(p.stdout))
        h.record(name, ok, f"exit {p.returncode}: {p.stderr.strip()} {p.stdout}")
    except (ValueError, KeyError, IndexError, TypeError) as exc:
        h.record(name, False, repr(exc))


def check_file_uri_limits(h: Harness, tmp: pathlib.Path) -> None:
    """file:// の無効化、読める大きさの上限、通常のファイルだけを読むことを検証する。"""
    command = "age get-attainment-date --age 1 --birth-date "
    (tmp / "big.txt").write_text("1" * (1024 * 1024 + 1), encoding="utf-8")
    (tmp / "limit.txt").write_text(
        "2000-01-01" + "\n" * (1024 * 1024 - 10), encoding="utf-8"
    )
    kinds = ("通常のファイルではない",)
    expect_error(h, "file:// device rejected", command + "file:///dev/zero", 255, kinds)
    expect_error(h, "file:// directory rejected", command + f"file://{tmp}", 255, kinds)
    size = ("1048576 バイト",)
    expect_error(h, "file:// oversize", command + "file://big.txt", 255, size, cwd=tmp)
    expect_error(
        h,
        "file:///dev/stdin oversize",
        command + "file:///dev/stdin",
        255,
        size,
        stdin_text="1" * (1024 * 1024 + 1),
    )
    accepted = run([*command.split(), "file://limit.txt"], cwd=tmp)
    h.record(
        "file:// at the size limit is read",
        accepted.returncode == 0,
        f"exit {accepted.returncode}: {accepted.stderr[:200]}",
    )
    disabled = ("RITSURYO_NO_FILE_URI",)
    uri = command + "file://limit.txt"
    expect_error(h, "--no-file-uri", uri + " --no-file-uri", 252, disabled, cwd=tmp)
    expect_error(
        h,
        "RITSURYO_NO_FILE_URI=1",
        uri,
        252,
        disabled,
        cwd=tmp,
        env={"RITSURYO_NO_FILE_URI": "1"},
    )
    for value in ["", "0"]:
        p = run(uri.split(), cwd=tmp, env={"RITSURYO_NO_FILE_URI": value})
        h.record(
            f"RITSURYO_NO_FILE_URI={value!r} keeps file://",
            p.returncode == 0,
            f"exit {p.returncode}: {p.stderr[:200]}",
        )


def check_usage_conflicts(h: Harness) -> None:
    """help の別名、単独で使う引数、--名前=値、使われないオプションの拒否を検証する。"""
    for level in [[], ["period"], ["period", "compute-expiry"]]:
        base = run([*level, "help"])
        for alias in ["--help", "-h"]:
            p = run([*level, alias])
            h.record(
                " ".join([*level, alias]),
                p.returncode == 0 and p.stderr == "" and p.stdout == base.stdout,
                f"exit {p.returncode}: {p.stderr.strip()}",
            )
    expiry = "period compute-expiry --event-date 2026-01-01"
    rollover = "period compute-rollover --date 2026-01-01"
    penalty = "penalty-tax compute-tax --tax 100000 --kind"
    for command, message in [
        ("help --unknown", "help"),
        ("--help --debug", "help"),
        ("period help --output json", "help"),
        (f"{expiry} --days 1 --help", "help"),
        ("--version period", "--version"),
        ("--version --debug", "--version"),
        ("--version --help", ""),
        ("period compute-expiry --describe --debug", "--describe"),
        ("period compute-expiry --describe --help", ""),
        ("period compute-expiry --event-date=2026-01-01 --days 1", "空白で区切って"),
        ("--output=text help", "空白で区切って"),
        (f"{expiry} --days 0", "1 以上の整数"),
        (f"{expiry} --weeks 0", "1 以上の整数"),
        (f"{expiry} --months 0", "1 以上の整数"),
        (f"{expiry} --years 0", "1 以上の整数"),
        (
            "age get-attainment-date --birth-date 2000-01-01 --age 0",
            "1 以上の整数",
        ),
        (f"{expiry} --days 1 --assume-no-trade-custom", "civil-142"),
        (f"{expiry} --days 1 --holiday-classes sunday", "civil-142"),
        (f"{expiry} --days 1 --no-new-year-general-holiday", "national-tax-10"),
        (
            f"{rollover} --rollover-rule civil-142 --new-year-general-holiday",
            "national-tax-10",
        ),
        (
            f"{rollover} --rollover-rule civil-procedure-95 --holiday-classes sunday",
            "civil-142",
        ),
        (
            "deadline get-income-tax-return-deadline --tax-year 2025 --new-year-general-holiday",
            "--new-year-general-holiday",
        ),
        (f"{penalty} no-return --timely-tax 1", "--timely-tax"),
        (f"{penalty} non-withholding --prior-tax 1", "--prior-tax"),
        (f"{penalty} underpayment --fraud --prior-tax 1", "--fraud が false"),
        (
            f"{penalty} underpayment --timing before-notice --timely-tax 1",
            "--timing",
        ),
    ]:
        expect_error(h, f"usage: {command}", command, 252, (message,))


def check_domain_limits(h: Harness) -> None:
    """人数、年、日付の範囲の境目と、範囲に関する Assumptions を検証する。"""
    expiry = "period compute-expiry --event-date"
    shares = "inheritance-tax compute-statutory-shares"
    total = "inheritance-tax compute-total-tax --taxable-value-total 1"
    income = "income-tax compute-tax --taxable-income 7000000 --tax-year"
    for command, message in [
        (f"{shares} --biological-children 1001", "1000 人"),
        (f"{shares} --spouse --biological-children 1000", "1000 人"),
        (f"{shares} --biological-children 100000000000", "1000 人"),
        (f"{total} --half-siblings 1001", "1000 人"),
        (f"{expiry} 0000-01-01 --days 1", "0001〜9999 年"),
        (f"{expiry} 9999-12-30 --days 1", "0001〜9999 年"),
        (f"{expiry} 2026-01-01 --days 99999999999999", "0001〜9999 年"),
        (f"{expiry} 2026-01-01 --months 99999999999999", "0001〜9999 年"),
        (f"{expiry} 2026-01-01 --years 99999999999999", "0001〜9999 年"),
        ("age get-attainment-date --birth-date 2000-01-01 --age 8001", "9999 年"),
        (f"{income} 2048", "2047 年分"),
    ]:
        expect_error(h, f"domain: {command}", command, 254, (message,))
    expect_json(
        h,
        "1000 heirs are accepted",
        f"{shares} --spouse --biological-children 999",
        lambda o: len(o["Result"]["Shares"]) == 1000,
    )

    def noted(text):
        return lambda o: any(text in a for a in o["Assumptions"])

    def not_noted(text):
        return lambda o: not any(text in a for a in o["Assumptions"])

    expect_json(
        h, "pre-1873 date note", f"{expiry} 1872-12-30 --days 1", noted("改暦ノ布告")
    )
    expect_json(
        h, "1873 has no note", f"{expiry} 1873-01-01 --days 1", not_noted("改暦")
    )
    expect_json(h, "2028 tax year note", f"{income} 2028", noted("2028 年分"))
    expect_json(h, "2047 is the last tax year", f"{income} 2047", noted("2047 年分"))
    expect_json(h, "2027 has no note", f"{income} 2027", not_noted("改正されない"))
    expect_json(
        h,
        "early payment note",
        "delinquency-tax compute-tax --tax 1000000 --legal-due-date 2026-03-16 "
        "--payment-date 2026-03-15",
        noted("法定納期限以前"),
    )


def check_special_law_holidays(h: Harness) -> None:
    """特別の法律による休日の規定名が、Article と Basis で一致することを検証する。"""
    enthronement = "天皇の即位の日及び即位礼正殿の儀の行われる日を休日とする法律"
    olympic = (
        "令和三年東京オリンピック競技大会\u30fb東京パラリンピック競技大会特別措置法"
    )
    for date, law, article, law_id in [
        (
            "1959-04-10",
            "皇太子明仁親王の結婚の儀の行われる日を休日とする法律",
            "本則",
            "",
        ),
        ("1989-02-24", "昭和天皇の大喪の礼の行われる日を休日とする法律", "本則", ""),
        ("1990-11-12", "即位礼正殿の儀の行われる日を休日とする法律", "本則", ""),
        (
            "1993-06-09",
            "皇太子徳仁親王の結婚の儀の行われる日を休日とする法律",
            "本則",
            "",
        ),
        ("2019-05-01", enthronement, "本則", "430AC0000000099"),
        ("2019-10-22", enthronement, "本則", "430AC0000000099"),
        ("2020-07-24", olympic, "第32条", "427AC0000000033"),
        ("2021-08-08", olympic, "第32条", "427AC0000000033"),
    ]:
        basis = {"Law": law, "Article": article, "LawId": law_id}
        expect_json(
            h,
            f"check-holiday {date} basis",
            f"holiday check-holiday --date {date}",
            lambda o, basis=basis: (
                o["Result"]["NationalHoliday"]["Article"]
                == f"{basis['Law']} {basis['Article']}"
                and basis in o["Basis"]
            ),
        )
        expect_json(
            h,
            f"list-holidays {date[:4]} basis",
            f"holiday list-holidays --year {date[:4]}",
            lambda o, date=date, basis=basis: (
                basis in o["Basis"]
                and any(
                    x["Date"] == date
                    and x["Article"] == f"{basis['Law']} {basis['Article']}"
                    for x in o["Result"]["Holidays"]
                )
            ),
        )


def check_describe_metadata(h: Harness) -> None:
    """--describe の Default、Minimum、AppliesWhen、OneOf を検証する。"""

    def param(out, name):
        return next(p for p in out["Parameters"] if p["Name"] == name)

    def expiry(out):
        return (
            out["OneOf"] == [["days", "weeks", "months", "years"]]
            and param(out, "days")["Minimum"] == 1
            and "Default" not in param(out, "event-date")
            and param(out, "rule")["Default"] == "civil"
            and param(out, "weeks")["AppliesWhen"]
            == [{"Parameter": "rule", "Values": ["civil"]}]
            and param(out, "holiday-classes")["AppliesWhen"]
            == [{"Parameter": "rollover-rule", "Values": ["civil-142"]}]
        )

    expect_json(h, "describe metadata", "period compute-expiry --describe", expiry)
    expect_json(
        h,
        "describe without alternatives",
        "age compute-age --describe",
        lambda o: o["OneOf"] == [],
    )


def main():
    """すべてのケースを実行して結果を出し、失敗があれば 1 を返す。"""
    if BIN is None:
        sys.exit("usage: test_cli.py <path to ritsuryo>")
    h = Harness()
    for name, cmd, code, expect in CASES:
        p = run(cmd.split())
        if code != 0:
            ok, detail = check_error_output(p, code)
            h.record(name, ok, detail)
            continue
        if p.returncode != 0 or p.stderr != "":
            h.record(
                name,
                False,
                f"exit {p.returncode}, expected 0: {p.stderr.strip()}",
            )
            continue
        try:
            out = json.loads(p.stdout)
        except ValueError as exc:
            h.record(name, False, f"invalid JSON output: {exc}: {p.stdout!r}")
            continue
        case_ok = True
        detail = ""
        if out.get("SchemaVersion") != "1":
            case_ok = False
            detail = "SchemaVersion missing"
        for path, value in expect.items():
            try:
                actual = lookup(out, path)
            except (KeyError, IndexError, TypeError) as exc:
                case_ok = False
                detail = f"missing path {path}: {exc}"
                break
            if actual != value:
                case_ok = False
                detail = f"{path} = {actual!r}, expected {value!r}"
                break
        h.record(name, case_ok, detail)

    with tempfile.TemporaryDirectory() as tmp_dir:
        tmp = pathlib.Path(tmp_dir)
        (tmp / "bd.txt").write_text("2000-01-01\n", encoding="utf-8")
        p_file = run(
            [
                "age",
                "get-attainment-date",
                "--birth-date",
                "file://bd.txt",
                "--age",
                "20",
            ],
            cwd=tmp,
        )
        try:
            file_out = json.loads(p_file.stdout) if p_file.returncode == 0 else {}
            h.record(
                "file:// value",
                p_file.returncode == 0
                and p_file.stderr == ""
                and lookup(file_out, "Result.AttainmentDate") == "2019-12-31",
                f"exit {p_file.returncode}: {p_file.stderr.strip()}",
            )
        except (ValueError, KeyError, TypeError) as exc:
            h.record("file:// value", False, str(exc))

        check_input_and_describe(h, tmp)
        check_file_uri_limits(h, tmp)

        next_year = holiday_last_year() + 1
        csv_file = tmp / "syukujitsu.csv"
        csv_file.write_bytes(
            (
                f"国民の祝日・休日月日,国民の祝日・休日名称\n{next_year}/1/1,元日\n"
            ).encode("shift_jis")
        )
        derived = holiday_last_year(csv_file)
        h.record(
            "holiday_last_year reads custom CSV",
            derived == next_year,
            f"got {derived}, expected {next_year}",
        )
        next_cases = {name: cmd for name, cmd, _, _ in build_cases(derived)}
        h.record(
            "year outside the data follows last_year",
            next_cases["year outside the data"]
            == f"holiday list-holidays --year {next_year + 1}",
        )
        h.record(
            "rollover outside the data follows last_year",
            next_cases["rollover outside the data"]
            == f"period compute-rollover --date {next_year}-12-29 --rollover-rule civil-procedure-95",
        )

    check_formats_debug_and_help(h)
    check_usage_conflicts(h)
    check_domain_limits(h)
    check_special_law_holidays(h)
    check_describe_metadata(h)

    for f in h.failures:
        print(f"  FAIL {f}", file=sys.stderr)
    print(f"cli: {h.passed} passed, {len(h.failures)} failed")
    return 1 if h.failures else 0


if __name__ == "__main__":
    sys.exit(main())
