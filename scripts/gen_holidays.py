"""内閣府の「国民の祝日」CSV から Ritsuryo/Holiday/Data/Generated.lean を生成する。

CSV（data/syukujitsu.csv、Shift_JIS）の行を年ごとの Lean の表 y1955 ... にし、年の順に並べた byYear と、
取得元、Last-Modified、SHA-256、年の範囲、行数の定義を書き出す。行の種類は名称で決める（kind_of）。
"""

import argparse
import csv
import datetime
import email.utils
import hashlib
import io
import json
import os
import pathlib
import sys
import tempfile
import urllib.request

URL = "https://www8.cao.go.jp/chosei/shukujitsu/syukujitsu.csv"
FETCH_TIMEOUT_SECONDS = 30
ROOT = pathlib.Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "data" / "syukujitsu.csv"
META_PATH = ROOT / "data" / "syukujitsu.json"
OUT_PATH = ROOT / "Ritsuryo" / "Holiday" / "Data" / "Generated.lean"

EXPECTED_HEADER = ["国民の祝日\u30fb休日月日", "国民の祝日\u30fb休日名称"]
REST = "休日"
TREATED_AS_NATIONAL = "休日（祝日扱い）"
SPECIAL_LAW = {"結婚の儀", "大喪の礼", "即位礼正殿の儀"}
NATIONAL_NAMES = {
    "元日",
    "成人の日",
    "建国記念の日",
    "天皇誕生日",
    "春分の日",
    "昭和の日",
    "みどりの日",
    "憲法記念日",
    "こどもの日",
    "海の日",
    "山の日",
    "敬老の日",
    "秋分の日",
    "スポーツの日",
    "体育の日",
    "体育の日（スポーツの日）",
    "文化の日",
    "勤労感謝の日",
}
BASIS = '@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]'


def atomic_write_bytes(path: pathlib.Path, data: bytes) -> None:
    """一時ファイルへ書き込んでから os.replace でアトミックに置き換える。"""
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, tmp_name = tempfile.mkstemp(dir=path.parent, prefix=f".{path.name}.")
    tmp_path = pathlib.Path(tmp_name)
    try:
        with os.fdopen(fd, "wb") as f:
            f.write(data)
        os.replace(tmp_path, path)
    except BaseException:
        tmp_path.unlink(missing_ok=True)
        raise


def atomic_write_text(path: pathlib.Path, text: str) -> None:
    """UTF-8 文字列を一時ファイル経由でアトミックに書き込む。"""
    atomic_write_bytes(path, text.encode("utf-8"))


def kind_of(name: str) -> str:
    """CSV の名称から Lean の EntryKind の名前を決める。未知の名称は例外にする。"""
    if name == REST:
        return "rest"
    if name == TREATED_AS_NATIONAL:
        return "treatedAsNational"
    if name in SPECIAL_LAW:
        return "specialLaw"
    if name in NATIONAL_NAMES:
        return "national"
    raise ValueError(f"unknown holiday name: {name!r}")


def parse_csv_bytes(
    raw: bytes,
) -> tuple[list[int], dict[int, list[tuple[int, int, str]]], int]:
    """Shift_JIS の CSV バイト列を検証し、(年一覧, 年別エントリ辞書, 総行数) を返す。"""
    try:
        decoded = raw.decode("shift_jis")
    except UnicodeDecodeError as exc:
        sys.exit(f"failed to decode CSV as Shift_JIS: {exc}")
    rows = list(csv.reader(io.StringIO(decoded)))
    if not rows:
        sys.exit("holiday CSV is empty")
    header = rows[0]
    if header != EXPECTED_HEADER:
        sys.exit(f"unexpected header: {header}")
    by_year: dict[int, list[tuple[int, int, str]]] = {}
    prev_date: datetime.date | None = None
    row_count = 0
    for line_no, row in enumerate(rows[1:], start=2):
        if not row:
            continue
        if len(row) != 2:
            sys.exit(f"line {line_no}: expected 2 columns, got {len(row)}: {row!r}")
        date_text, name = row
        parts = date_text.split("/")
        if len(parts) != 3:
            sys.exit(f"line {line_no}: invalid date format {date_text!r}")
        try:
            y, m, d = (int(x) for x in parts)
            cur_date = datetime.date(y, m, d)
        except ValueError as exc:
            sys.exit(f"line {line_no}: invalid calendar date {date_text!r}: {exc}")
        if prev_date is not None and cur_date <= prev_date:
            sys.exit(
                f"line {line_no}: date {cur_date.isoformat()} is not strictly after "
                f"{prev_date.isoformat()}"
            )
        try:
            kind_of(name)
        except ValueError as exc:
            sys.exit(f"line {line_no}: {exc}")
        prev_date = cur_date
        row_count += 1
        by_year.setdefault(y, []).append((m, d, name))
    if not by_year:
        sys.exit("holiday CSV has no data rows")
    years = sorted(by_year)
    if years != list(range(years[0], years[-1] + 1)):
        sys.exit("years are not contiguous")
    return years, by_year, row_count


def fetch() -> None:
    """CSV を内閣府から取り直し、検証完了後に data/ の CSV と JSON をアトミック更新する。"""
    with urllib.request.urlopen(URL, timeout=FETCH_TIMEOUT_SECONDS) as response:
        body = response.read()
        last_modified = response.headers["Last-Modified"]
    if not last_modified:
        sys.exit("missing Last-Modified header in Cabinet Office response")
    try:
        parsed = email.utils.parsedate_to_datetime(last_modified)
    except (TypeError, ValueError) as exc:
        sys.exit(f"invalid Last-Modified header {last_modified!r}: {exc}")
    if parsed.tzinfo is None:
        parsed = parsed.replace(tzinfo=datetime.UTC)
    stamp = parsed.astimezone(datetime.UTC).strftime("%Y-%m-%dT%H:%M:%SZ")
    parse_csv_bytes(body)
    meta_text = json.dumps({"Source": URL, "LastModified": stamp}, indent=2) + "\n"
    atomic_write_bytes(CSV_PATH, body)
    atomic_write_text(META_PATH, meta_text)


def lean_string(s: str) -> str:
    """Lean の文字列リテラルにする。"""
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def render() -> str:
    """CSV と data/syukujitsu.json から Generated.lean の中身を作る。"""
    raw = CSV_PATH.read_bytes()
    meta = json.loads(META_PATH.read_text(encoding="utf-8"))
    years, by_year, row_count = parse_csv_bytes(raw)
    out = [
        "module",
        "",
        "public import Ritsuryo.Holiday.Data",
        "meta import Ritsuryo.Basis",
        "",
        "/-!",
        "# 内閣府「国民の祝日」CSV から生成した祝日データ",
        "",
        "`scripts/gen_holidays.py` が `data/syukujitsu.csv` と `data/syukujitsu.json` から自動生成する。",
        "手で編集せず `make holidays` で再生成する。",
        "-/",
        "",
        "@[expose] public section",
        "",
        "namespace Ritsuryo.Holiday.Data",
        "",
        "/-- 内閣府の祝日 CSV の取得元 URL。 -/",
        BASIS,
        f"def source : String := {lean_string(meta['Source'])}",
        "",
        "/-- 取得時の `Last-Modified`（UTC、ISO 8601 形式）。 -/",
        BASIS,
        f"def lastModified : String := {lean_string(meta['LastModified'])}",
        "",
        "/-- `data/syukujitsu.csv` の SHA-256 ハッシュ値（16 進小文字）。 -/",
        BASIS,
        f"def sha256 : String := {lean_string(hashlib.sha256(raw).hexdigest())}",
        "",
        "/-- CSV に収録されている最初の西暦年。 -/",
        BASIS,
        f"def firstYear : Int := {years[0]}",
        "",
        "/-- CSV に収録されている最後の西暦年。 -/",
        BASIS,
        f"def lastYear : Int := {years[-1]}",
        "",
        "/-- CSV に収録されている祝日と休日の総行数。 -/",
        BASIS,
        f"def rowCount : Nat := {row_count}",
    ]
    for y in years:
        out += [
            "",
            f"/-- {y} 年の祝日と休日の行一覧。 -/",
            BASIS,
            f"def y{y} : List Entry := [",
        ]
        entries = [
            f"  ⟨{m}, {d}, {lean_string(name)}, .{kind_of(name)}⟩"
            for m, d, name in by_year[y]
        ]
        out.append(",\n".join(entries))
        out.append("]")
    out += [
        "",
        "/-- `firstYear` から `lastYear` まで年順に並べた祝日と休日の表。 -/",
        BASIS,
        "def byYear : List (List Entry) := [",
    ]
    out.append(",\n".join(f"  y{y}" for y in years))
    out += ["]", "", "end Ritsuryo.Holiday.Data", ""]
    return "\n".join(out)


def main() -> None:
    """--fetch で CSV を取り直し、--check で生成済みのファイルとの差を検査し、どちらもなければ書き出す。"""
    parser = argparse.ArgumentParser(
        description="Generate Ritsuryo/Holiday/Data/Generated.lean from the Cabinet Office CSV."
    )
    parser.add_argument(
        "--fetch",
        action="store_true",
        help="download the CSV into data/ before generating",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="fail if the committed Lean file differs from the CSV",
    )
    args = parser.parse_args()
    if args.fetch:
        fetch()
    text = render()
    if args.check:
        if OUT_PATH.read_text(encoding="utf-8") != text:
            sys.exit(f"{OUT_PATH.relative_to(ROOT)} is out of date; run make holidays")
        return
    atomic_write_text(OUT_PATH, text)


if __name__ == "__main__":
    main()
