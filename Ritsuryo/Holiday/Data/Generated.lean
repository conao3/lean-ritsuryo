module

public import Ritsuryo.Holiday.Data
meta import Ritsuryo.Basis

/-!
# 内閣府「国民の祝日」CSV から生成した祝日データ

`scripts/gen_holidays.py` が `data/syukujitsu.csv` と `data/syukujitsu.json` から自動生成する。
手で編集せず `make holidays` で再生成する。
-/

@[expose] public section

namespace Ritsuryo.Holiday.Data

/-- 内閣府の祝日 CSV の取得元 URL。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def source : String := "https://www8.cao.go.jp/chosei/shukujitsu/syukujitsu.csv"

/-- 取得時の `Last-Modified`（UTC、ISO 8601 形式）。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def lastModified : String := "2026-02-02T00:30:17Z"

/-- `data/syukujitsu.csv` の SHA-256 ハッシュ値（16 進小文字）。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def sha256 : String := "cec37a743c96995cdb9cb52b685c9003634682a9b0e1a640a6b9b96881fe964a"

/-- CSV に収録されている最初の西暦年。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def firstYear : Int := 1955

/-- CSV に収録されている最後の西暦年。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def lastYear : Int := 2027

/-- CSV に収録されている祝日と休日の総行数。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def rowCount : Nat := 1067

/-- 1955 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1955 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 24, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1956 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1956 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1957 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1957 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1958 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1958 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1959 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1959 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 10, "結婚の儀", .specialLaw⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 24, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1960 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1960 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1961 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1961 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1962 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1962 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1963 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1963 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 24, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1964 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1964 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1965 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1965 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1966 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1966 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1967 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1967 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 24, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1968 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1968 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1969 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1969 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1970 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1970 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1971 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1971 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 24, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1972 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1972 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1973 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1973 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨9, 24, "休日", .rest⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1974 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1974 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 16, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1975 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1975 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 24, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩
]

/-- 1976 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1976 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨10, 11, "休日", .rest⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1977 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1977 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1978 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1978 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨1, 16, "休日", .rest⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1979 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1979 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 12, "休日", .rest⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 24, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1980 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1980 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩
]

/-- 1981 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1981 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1982 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1982 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨3, 22, "休日", .rest⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨10, 11, "休日", .rest⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1983 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1983 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1984 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1984 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨1, 16, "休日", .rest⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨9, 24, "休日", .rest⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1985 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1985 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 16, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1986 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1986 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩
]

/-- 1987 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1987 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1988 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1988 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨3, 21, "休日", .rest⟩,
  ⟨4, 29, "天皇誕生日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 1989 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1989 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨1, 16, "休日", .rest⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 24, "大喪の礼", .specialLaw⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1990 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1990 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 12, "休日", .rest⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨9, 24, "休日", .rest⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 12, "即位礼正殿の儀", .specialLaw⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩,
  ⟨12, 24, "休日", .rest⟩
]

/-- 1991 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1991 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 16, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1992 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1992 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1993 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1993 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨6, 9, "結婚の儀", .specialLaw⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨10, 11, "休日", .rest⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1994 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1994 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1995 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1995 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨1, 16, "休日", .rest⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1996 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1996 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 12, "休日", .rest⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 16, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1997 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1997 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨7, 21, "休日", .rest⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1998 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1998 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 1999 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y1999 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 15, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨3, 22, "休日", .rest⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨10, 11, "休日", .rest⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2000 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2000 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 10, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 9, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2001 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2001 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 8, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 12, "休日", .rest⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨9, 24, "休日", .rest⟩,
  ⟨10, 8, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩,
  ⟨12, 24, "休日", .rest⟩
]

/-- 2002 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2002 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 14, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 16, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 14, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2003 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2003 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 13, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 21, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 13, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2004 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2004 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 12, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 19, "海の日", .national⟩,
  ⟨9, 20, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 11, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2005 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2005 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 10, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨3, 21, "休日", .rest⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 18, "海の日", .national⟩,
  ⟨9, 19, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2006 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2006 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 9, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "みどりの日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "休日", .rest⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 17, "海の日", .national⟩,
  ⟨9, 18, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 9, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2007 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2007 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 8, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 12, "休日", .rest⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 16, "海の日", .national⟩,
  ⟨9, 17, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨9, 24, "休日", .rest⟩,
  ⟨10, 8, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩,
  ⟨12, 24, "休日", .rest⟩
]

/-- 2008 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2008 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 14, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 21, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 13, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2009 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2009 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 12, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 21, "敬老の日", .national⟩,
  ⟨9, 22, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 12, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2010 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2010 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 11, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨3, 22, "休日", .rest⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 19, "海の日", .national⟩,
  ⟨9, 20, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 11, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2011 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2011 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 10, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 18, "海の日", .national⟩,
  ⟨9, 19, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2012 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2012 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 9, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 16, "海の日", .national⟩,
  ⟨9, 17, "敬老の日", .national⟩,
  ⟨9, 22, "秋分の日", .national⟩,
  ⟨10, 8, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩,
  ⟨12, 24, "休日", .rest⟩
]

/-- 2013 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2013 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 14, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 15, "海の日", .national⟩,
  ⟨9, 16, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 14, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2014 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2014 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 13, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 21, "海の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 13, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2015 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2015 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 12, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨9, 21, "敬老の日", .national⟩,
  ⟨9, 22, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 12, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2016 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2016 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 11, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨3, 21, "休日", .rest⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 18, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 19, "敬老の日", .national⟩,
  ⟨9, 22, "秋分の日", .national⟩,
  ⟨10, 10, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2017 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2017 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 9, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 17, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 18, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 9, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩
]

/-- 2018 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2018 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 8, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 12, "休日", .rest⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 16, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 17, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨9, 24, "休日", .rest⟩,
  ⟨10, 8, "体育の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨12, 23, "天皇誕生日", .national⟩,
  ⟨12, 24, "休日", .rest⟩
]

/-- 2019 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2019 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 14, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨4, 30, "休日", .rest⟩,
  ⟨5, 1, "休日（祝日扱い）", .treatedAsNational⟩,
  ⟨5, 2, "休日", .rest⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 15, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨8, 12, "休日", .rest⟩,
  ⟨9, 16, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 14, "体育の日（スポーツの日）", .national⟩,
  ⟨10, 22, "休日（祝日扱い）", .treatedAsNational⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 2020 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2020 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 13, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨2, 24, "休日", .rest⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 23, "海の日", .national⟩,
  ⟨7, 24, "スポーツの日", .national⟩,
  ⟨8, 10, "山の日", .national⟩,
  ⟨9, 21, "敬老の日", .national⟩,
  ⟨9, 22, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 2021 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2021 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 11, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 22, "海の日", .national⟩,
  ⟨7, 23, "スポーツの日", .national⟩,
  ⟨8, 8, "山の日", .national⟩,
  ⟨8, 9, "休日", .rest⟩,
  ⟨9, 20, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 2022 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2022 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 10, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 18, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 19, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 10, "スポーツの日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 2023 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2023 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 2, "休日", .rest⟩,
  ⟨1, 9, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 17, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 18, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 9, "スポーツの日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 2024 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2024 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 8, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 12, "休日", .rest⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 15, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨8, 12, "休日", .rest⟩,
  ⟨9, 16, "敬老の日", .national⟩,
  ⟨9, 22, "秋分の日", .national⟩,
  ⟨9, 23, "休日", .rest⟩,
  ⟨10, 14, "スポーツの日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 4, "休日", .rest⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 2025 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2025 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 13, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨2, 24, "休日", .rest⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 21, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 15, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 13, "スポーツの日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩,
  ⟨11, 24, "休日", .rest⟩
]

/-- 2026 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2026 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 12, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨3, 20, "春分の日", .national⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨5, 6, "休日", .rest⟩,
  ⟨7, 20, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 21, "敬老の日", .national⟩,
  ⟨9, 22, "休日", .rest⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 12, "スポーツの日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- 2027 年の祝日と休日の行一覧。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def y2027 : List Entry := [
  ⟨1, 1, "元日", .national⟩,
  ⟨1, 11, "成人の日", .national⟩,
  ⟨2, 11, "建国記念の日", .national⟩,
  ⟨2, 23, "天皇誕生日", .national⟩,
  ⟨3, 21, "春分の日", .national⟩,
  ⟨3, 22, "休日", .rest⟩,
  ⟨4, 29, "昭和の日", .national⟩,
  ⟨5, 3, "憲法記念日", .national⟩,
  ⟨5, 4, "みどりの日", .national⟩,
  ⟨5, 5, "こどもの日", .national⟩,
  ⟨7, 19, "海の日", .national⟩,
  ⟨8, 11, "山の日", .national⟩,
  ⟨9, 20, "敬老の日", .national⟩,
  ⟨9, 23, "秋分の日", .national⟩,
  ⟨10, 11, "スポーツの日", .national⟩,
  ⟨11, 3, "文化の日", .national⟩,
  ⟨11, 23, "勤労感謝の日", .national⟩
]

/-- `firstYear` から `lastYear` まで年順に並べた祝日と休日の表。 -/
@[ritsuryo_basis "国民の祝日に関する法律" "第2条"]
def byYear : List (List Entry) := [
  y1955,
  y1956,
  y1957,
  y1958,
  y1959,
  y1960,
  y1961,
  y1962,
  y1963,
  y1964,
  y1965,
  y1966,
  y1967,
  y1968,
  y1969,
  y1970,
  y1971,
  y1972,
  y1973,
  y1974,
  y1975,
  y1976,
  y1977,
  y1978,
  y1979,
  y1980,
  y1981,
  y1982,
  y1983,
  y1984,
  y1985,
  y1986,
  y1987,
  y1988,
  y1989,
  y1990,
  y1991,
  y1992,
  y1993,
  y1994,
  y1995,
  y1996,
  y1997,
  y1998,
  y1999,
  y2000,
  y2001,
  y2002,
  y2003,
  y2004,
  y2005,
  y2006,
  y2007,
  y2008,
  y2009,
  y2010,
  y2011,
  y2012,
  y2013,
  y2014,
  y2015,
  y2016,
  y2017,
  y2018,
  y2019,
  y2020,
  y2021,
  y2022,
  y2023,
  y2024,
  y2025,
  y2026,
  y2027
]

end Ritsuryo.Holiday.Data
