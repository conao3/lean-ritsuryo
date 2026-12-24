module

public import Ritsuryo.Cli.Json

/-!
# コマンド表の型と、引数の解析・`help`

`ritsuryo` の CLI は AWS CLI と同じ文法をとる。

```
ritsuryo [グローバルオプション] <command> <subcommand> [--parameter value ...]
```

- パラメータ名は `--kebab-case`。真偽値は `--flag` / `--no-flag`、並びは空白区切りの値、構造体の並びは
  shorthand 構文 `Key=Value,Key2=Value2` で渡す。値が `file://` で始まるときはファイルの中身を読む。
  読むのは通常のファイルと標準入力（`file:///dev/stdin`）に限り、大きさは `fileSizeLimit` までとする。
  `--no-file-uri` か環境変数 `RITSURYO_NO_FILE_URI` で、`file://` の値をすべて拒否する。
- `help` はどの階層でも使える（`ritsuryo help`、`ritsuryo period help`、`ritsuryo period compute-expiry help`）。
  `--help` と `-h` は、同じ階層の `help` の別名になる。`help` と `--version` は計算のパラメータや
  ほかのグローバルオプションと併用できない。

コマンドは `Command`・`Subcommand`・`Param` の表で定義する（表の本体は `Ritsuryo/Cli/Commands.lean`）。
解析（`parse`）、`help` の文面（`topHelp`・`commandHelp`・`subcommandHelp`）、
値の検査（`checkValue`）は、すべてこの表の `Param` から作るので、パラメータを足すときは表に 1 行書けば済む。

解析は 2 段で行う。`scan` がグローバルオプション・位置引数・`--name value...` の組に分け、
`bindParams` がサブコマンドの `Param` に照らして値を検査し、PascalCase のキーと JSON の値の組（`Args`）にする。

パラメータの間の条件（ほかのパラメータの値によって使われないもの、どれか 1 つだけを渡すもの）も表に持たせ、
`checkApplies` が検査し、`--describe` が JSON で出す。

誤りは `CliError` に終了コードを持たせて返す。252 はコマンドやパラメータの誤り、254 は計算の扱う範囲の外
（存在しない日付、前後が逆の日付、祝日データの範囲外の年など）、255 はそれ以外の失敗になる。
-/

@[expose] public section

namespace Ritsuryo.Cli

/-- CLI の誤り。終了コードとエラーメッセージを持つ。 -/
structure CliError where
  code : UInt32
  message : String

/-- コマンドやパラメータの誤り（終了コード 252）。 -/
def usageError (message : String) : CliError := ⟨252, message⟩

/-- 入力が計算の扱う範囲の外にある（終了コード 254）。存在しない日付、前後が逆の日付、
祝日データの範囲外の年など。 -/
def domainError (message : String) : CliError := ⟨254, message⟩

/-- それ以外の失敗（終了コード 255）。 -/
def otherError (message : String) : CliError := ⟨255, message⟩

/-- パラメータの値の型。検査（`checkValue`）と `help` の型名はこの型から決まる。 -/
inductive ParamType where
  /-- `YYYY-MM-DD` 形式の日付の文字列 -/
  | date
  /-- 0 以上の整数 -/
  | nat
  /-- 真偽値（`--flag` / `--no-flag`） -/
  | flag
  /-- 小数第1位までの 10 進数の文字列（割合など） -/
  | decimal
  /-- `values` のどれか 1 つの文字列 -/
  | enum (values : List String)
  /-- `values` のどれかの文字列の並び -/
  | enumList (values : List String)
  /-- フィールドの型を決めた構造体の並び。コマンドラインでは shorthand 構文で渡す -/
  | structList (fields : List (String × ParamType))

/-- パラメータが使われるための条件。`param` の値（渡されていなければ既定値）が `values` のどれかであること。 -/
structure Condition where
  /-- 条件に使うパラメータの kebab-case の名前 -/
  param : String
  values : List Json

/-- サブコマンドの 1 つのパラメータ。`name` は `--` を除いた kebab-case の名前。 -/
structure Param where
  name : String
  type : ParamType
  help : String
  required : Bool := false
  /-- 渡されていないときに計算が使う値。ほかの入力から決まるものや、省略が意味を持つものは `none` -/
  default : Option Json := none
  /-- 整数の下限 -/
  minimum : Nat := 0
  /-- このパラメータが使われる条件。すべてを満たさないときに明示して渡すと終了コード 252 になる -/
  appliesWhen : List Condition := []

/-- kebab-case の名前を PascalCase にする（`event-date` は `EventDate`）。 -/
def pascalCase (kebab : String) : String :=
  String.join ((kebab.splitOn "-").map fun w => w.capitalize)

/-- パラメータの JSON のキー。`Args` のキーに使う。 -/
def Param.key (p : Param) : String :=
  pascalCase p.name

/-- 検査を済ませたパラメータの値。PascalCase のキーと JSON の値の組で、サブコマンドの実行関数に渡す。 -/
structure Args where
  values : Array (String × Json)

namespace Args

/-- キーの値。渡されていなければ `none`。 -/
def get? (a : Args) (key : String) : Option Json :=
  (a.values.find? (·.1 == key)).map (·.2)

/-- キーの文字列の値。 -/
def str? (a : Args) (key : String) : Option String :=
  match a.get? key with
  | some (.str s) => some s
  | _ => none

/-- キーの非負整数の値。負の数は `none`。 -/
def nat? (a : Args) (key : String) : Option Nat :=
  match a.get? key with
  | some (.num n) => if n ≥ 0 then some n.toNat else none
  | _ => none

/-- キーの真偽値。渡されていなければ `default`。 -/
def flag (a : Args) (key : String) (default : Bool) : Bool :=
  match a.get? key with
  | some (.bool b) => b
  | _ => default

/-- キーの文字列の並び。 -/
def strs? (a : Args) (key : String) : Option (List String) :=
  match a.get? key with
  | some (.arr xs) => some (xs.toList.filterMap fun | .str s => some s | _ => none)
  | _ => none

end Args

/-- サブコマンド。`help` の説明、パラメータの表、出力の雛形、実行関数を持つ。 -/
structure Subcommand where
  name : String
  help : String
  params : List Param
  /-- ちょうど 1 つを渡すパラメータの組（kebab-case の名前）の並び -/
  oneOf : List (List String) := []
  outputSkeleton : Json
  run : Args → Except CliError Json

/-- コマンド（`period`、`holiday` など）。サブコマンドの表を持つ。 -/
structure Command where
  name : String
  help : String
  subcommands : List Subcommand

/-- `--output` の出力形式。`json`（既定）、`text`（AWS CLI と同じタブ区切り）、`table`。 -/
inductive OutputFormat where
  | json
  | text
  | table

/-- グローバルオプション。どのサブコマンドの前後に置いてもよい。 -/
structure Globals where
  output : OutputFormat := .json
  /-- `--output` が明示されたか -/
  outputGiven : Bool := false
  /-- `help` の別名 `--help`、`-h` が渡されたか -/
  help : Bool := false
  /-- `file://` の値を拒否する -/
  noFileUri : Bool := false
  debug : Bool := false
  version : Bool := false
  /-- 計算を実行せずにサブコマンドの仕様を JSON で出力する -/
  describe : Bool := false

/-- 解析の結果、何をするか。バージョンの表示、`help`、サブコマンドの実行のどれか。 -/
inductive Invocation where
  | version
  /-- `path` はコマンド名とサブコマンド名の並び。空なら最上位の `help` -/
  | help (path : List String)
  /-- サブコマンドの機械可読な仕様を出力する -/
  | describe (cmd : Command) (sub : Subcommand)
  | run (cmd : Command) (sub : Subcommand) (args : Args)

/-- `help` に出す型の説明。 -/
def typeName : ParamType → String
  | .date => "string (YYYY-MM-DD)"
  | .nat => "integer"
  | .flag => "boolean"
  | .decimal => "string (decimal, one fractional digit)"
  | .enum vs => "string, one of: " ++ " | ".intercalate vs
  | .enumList vs => "list of strings, each one of: " ++ " | ".intercalate vs
  | .structList fields =>
    "list of structures: " ++ ", ".intercalate (fields.map fun (k, t) => s!"{k}=" ++ match t with
      | .nat => "integer"
      | .decimal => "decimal"
      | .date => "YYYY-MM-DD"
      | .enum vs => " | ".intercalate vs
      | _ => "value")

/-- パラメータの型を、安定した種別名と列挙値またはフィールドの構造化メタデータで JSON にする。 -/
def describeParamType : ParamType → Json
  | .date => .obj #[("Kind", .str "date"), ("Format", .str "YYYY-MM-DD")]
  | .nat => .obj #[("Kind", .str "natural")]
  | .flag => .obj #[("Kind", .str "boolean")]
  | .decimal => .obj #[("Kind", .str "decimal"), ("MaxFractionalDigits", .num 1)]
  | .enum vs => .obj #[("Kind", .str "enum"), ("Values", .arr (vs.toArray.map .str))]
  | .enumList vs => .obj #[("Kind", .str "enum-list"), ("Values", .arr (vs.toArray.map .str))]
  | .structList fields =>
    .obj #[("Kind", .str "structure-list"), ("Fields", .arr (fields.attach.toArray.map fun f =>
      .obj #[("Name", .str f.val.1), ("Type", describeParamType f.val.2)]))]
termination_by t => sizeOf t
decreasing_by
  rcases f with ⟨⟨k, t⟩, hm⟩
  have h := List.sizeOf_lt_of_mem hm
  simp at h ⊢ <;> omega

/-- 1 つのパラメータの仕様 JSON。`Default`、`Minimum`、`AppliesWhen` は、値があるときだけ出す。 -/
def describeParam (p : Param) : Json :=
  let default := match p.default with
    | some v => #[("Default", v)]
    | none => #[]
  let minimum := if p.minimum > 0 then #[("Minimum", Json.num p.minimum)] else #[]
  let applies := if p.appliesWhen.isEmpty then #[] else
    #[("AppliesWhen", Json.arr (p.appliesWhen.toArray.map fun c =>
      .obj #[("Parameter", .str c.param), ("Values", .arr c.values.toArray)]))]
  .obj (#[("Name", .str p.name), ("Key", .str p.key), ("Required", .bool p.required),
    ("Description", .str p.help), ("Type", describeParamType p.type)] ++
    default ++ minimum ++ applies)

/-- `help` と入力検証が使うパラメータ表から、サブコマンドの仕様 JSON を組み立てる。
`OneOf` は、ちょうど 1 つを渡すパラメータ名の組の並びで、組がなければ空になる。 -/
def describeSubcommand (c : Command) (s : Subcommand) : Json :=
  .obj #[("SchemaVersion", .str "1"), ("Command", .str c.name), ("Subcommand", .str s.name),
    ("Description", .str s.help), ("Parameters", .arr (s.params.toArray.map describeParam)),
    ("OneOf", .arr (s.oneOf.toArray.map fun group => .arr (group.toArray.map .str))),
    ("OutputExample", s.outputSkeleton)]

/-- `ritsuryo help` の文面。グローバルオプションとコマンドの一覧を出す。 -/
def topHelp (commands : List Command) : String :=
  let lines := commands.map fun c => s!"    {c.name}\n        {c.help}"
  "NAME\n    ritsuryo\n\nDESCRIPTION\n    日本法の期間計算と税額計算を、Lean 4 で条文の仕様との一致を証明した関数で行う。\n\n" ++
    "SYNOPSIS\n    ritsuryo [options] <command> <subcommand> [parameters]\n\n" ++
    "GLOBAL OPTIONS\n    --output (string) json | text | table（既定は json）\n" ++
    "    --debug (boolean) 解析したパラメータを標準エラーに出す\n" ++
    "    --version (boolean) バージョンを出す\n" ++
    "    --describe (boolean) サブコマンドのパラメータと出力例を JSON で出す\n" ++
    "    --help, -h (boolean) 同じ階層の help を出す\n" ++
    "    --no-file-uri (boolean) file:// で始まる値を拒否する" ++
    "（環境変数 RITSURYO_NO_FILE_URI=1 でも同じ）\n\n" ++
    "AVAILABLE COMMANDS\n" ++ "\n".intercalate lines ++ "\n    help\n"

/-- `ritsuryo <command> help` の文面。サブコマンドの一覧を出す。 -/
def commandHelp (c : Command) : String :=
  let lines := c.subcommands.map fun s => s!"    {s.name}\n        {s.help}"
  s!"NAME\n    {c.name}\n\nDESCRIPTION\n    {c.help}\n\n" ++
    s!"SYNOPSIS\n    ritsuryo {c.name} <subcommand> [parameters]\n\n" ++
    "AVAILABLE SUBCOMMANDS\n" ++ "\n".intercalate lines ++ "\n    help\n"

/-- `help` の SYNOPSIS に出す 1 つのパラメータの書き方。必須でないものは `[...]` で囲む。 -/
def synopsisOf (p : Param) : String :=
  let value := match p.type with
    | .flag => s!"--{p.name} | --no-{p.name}"
    | .enumList _ => s!"--{p.name} <value> [<value>...]"
    | .structList fields =>
      let one := ",".intercalate (fields.map fun (k, _) => s!"{k}=<value>")
      s!"--{p.name} {one} [{one}...]"
    | _ => s!"--{p.name} <value>"
  if p.required then value else s!"[{value}]"

/-- `ritsuryo <command> <subcommand> help` の文面。パラメータの一覧と出力の雛形を出す。 -/
def subcommandHelp (c : Command) (s : Subcommand) : String :=
  let syn := s.params.map fun p => "      " ++ synopsisOf p
  let opts := s.params.map fun p =>
    s!"    --{p.name} ({typeName p.type}){if p.required then " 必須" else ""}\n        {p.help}"
  s!"NAME\n    {s.name}\n\nDESCRIPTION\n    {s.help}\n\n" ++
    s!"SYNOPSIS\n    ritsuryo {c.name} {s.name}\n" ++ "\n".intercalate syn ++
    "\n\nOPTIONS\n" ++ "\n\n".intercalate opts ++
    "\n\nOUTPUT\n" ++ (Json.pretty s.outputSkeleton) ++ "\n"

/-- 空でなく、数字だけからなる文字列か。 -/
def isDigits (s : String) : Bool :=
  !s.isEmpty && s.all Char.isDigit

/-- `YYYY-MM-DD` の形か。実在する日付かどうかは見ない（それは `parseDate` が確かめ、終了コード 254 にする）。 -/
def validDateFormat (s : String) : Bool :=
  match s.splitOn "-" with
  | [y, m, d] => y.length == 4 && m.length == 2 && d.length == 2 && isDigits y && isDigits m &&
    isDigits d
  | _ => false

/-- 小数第1位までの 10 進数か（`1.8`、`2`）。 -/
def validDecimal (s : String) : Bool :=
  match s.splitOn "." with
  | [i] => isDigits i
  | [i, f] => isDigits i && f.length == 1 && isDigits f
  | _ => false

/-- 小数第1位までの 10 進数を 10 倍した自然数にする（`1.8` は 18）。 -/
def parseTenths (s : String) : Option Nat :=
  if !validDecimal s then none
  else match s.splitOn "." with
    | [i] => i.toNat?.map (· * 10)
    | [i, f] => do
      let a ← i.toNat?
      let b ← f.toNat?
      if f.length == 1 then some (a * 10 + b) else none
    | _ => none

/-- 構造体の 1 つのフィールドの値を確かめる。shorthand 構文の値は文字列で来るので、整数のフィールドは数に直す。 -/
def checkField (t : ParamType) (v : Json) : Option Json :=
  match t, v with
  | .nat, .num n => if n ≥ 0 then some v else none
  | .nat, .str s => if isDigits s then s.toNat?.map (.num ·) else none
  | .decimal, .str s => if validDecimal s then some v else none
  | .decimal, .num n => if n ≥ 0 then some (.str (toString n)) else none
  | .date, .str s => if validDateFormat s then some v else none
  | .enum vs, .str s => if vs.contains s then some v else none
  | _, _ => none

/-- パラメータの型に照らして値を検査し、型に合わせた JSON にする。整数の文字列は数に直す。
合わないときは終了コード 252 の誤りにする。 -/
def checkValue (p : Param) (v : Json) : Except CliError Json :=
  let bad (what : String) : Except CliError Json :=
    throw (usageError s!"--{p.name} ({p.key}) には {what} を渡す")
  let nat (n : Int) : Except CliError Json :=
    if n ≥ p.minimum then pure (.num n) else bad s!"{p.minimum} 以上の整数"
  match p.type, v with
  | .date, .str s => if validDateFormat s then pure v else bad "YYYY-MM-DD 形式の日付"
  | .date, _ => bad "YYYY-MM-DD 形式の日付"
  | .nat, .num n => nat n
  | .nat, .str s => nat (if isDigits s then (s.toNat?.map Int.ofNat).getD (-1) else -1)
  | .nat, _ => nat (-1)
  | .flag, .bool _ => pure v
  | .flag, _ => bad "真偽値"
  | .enum vs, .str s => if vs.contains s then pure v else bad (" | ".intercalate vs ++ " のいずれか")
  | .enum vs, _ => bad (" | ".intercalate vs ++ " のいずれか")
  | .enumList vs, .arr xs =>
    if xs.isEmpty then throw (usageError s!"--{p.name} に値がない")
    else if xs.all fun | .str s => vs.contains s | _ => false then
      let seen := xs.foldl (init := (#[] : Array String)) fun acc x =>
        match x with
        | .str s => if acc.contains s then acc else acc.push s
        | _ => acc
      pure (.arr (seen.map .str))
    else bad (" | ".intercalate vs ++ " の並び")
  | .enumList vs, _ => bad (" | ".intercalate vs ++ " の並び")
  | .decimal, .str s => if validDecimal s then pure v else bad "小数第1位までの数"
  | .decimal, .num n => if n ≥ 0 then pure (.str (toString n)) else bad "小数第1位までの数"
  | .decimal, _ => bad "小数第1位までの数"
  | .structList fields, .arr xs => do
    if xs.isEmpty then throw (usageError s!"--{p.name} に値がない")
    let what := "構造体（" ++ ",".intercalate (fields.map (·.1 ++ "=…")) ++ "）の並び"
    let mut items : Array Json := #[]
    for x in xs do
      let item := s!"--{p.name} の {items.size + 1} 番目"
      let .obj kvs := x | throw (usageError s!"{item} は {what} の要素ではない")
      let mut checked : Array (String × Json) := #[]
      for (k, fv) in kvs do
        let some (_, t) := fields.find? (·.1 == k)
          | throw (usageError s!"{item} に {k} というフィールドはない")
        if checked.any (·.1 == k) then
          throw (usageError s!"{item} の {k} が重複している")
        let some fv' := checkField t fv
          | throw (usageError s!"{item} の {k} の値が正しくない")
        checked := checked.push (k, fv')
      for (k, _) in fields do
        if !(checked.any (·.1 == k)) then throw (usageError s!"{item} の {k} がない")
      items := items.push (.obj checked)
    pure (.arr items)
  | .structList fields, _ => bad ("構造体（" ++ ",".intercalate (fields.map (·.1 ++ "=…")) ++ "）の並び")

/-- shorthand 構文 `Key=Value,Key2=Value2` を JSON のオブジェクトにする。 -/
def parseShorthand (s : String) : Option Json := do
  let pairs ← (s.splitOn ",").mapM fun kv => match kv.splitOn "=" with
    | [k, v] => if k.isEmpty then none else some (k, Json.str v)
    | _ => none
  return .obj pairs.toArray

/-- `file://` で読む内容の大きさの上限（1 MiB）。 -/
def fileSizeLimit : Nat := 1048576

/-- 値の読み取り方。1 回の実行で共有する。 -/
structure ReadContext where
  /-- 標準入力をすでに読んだか。`none` なら確かめない -/
  stdinUsed : Option (IO.Ref Bool) := none
  /-- `file://` の値を拒否する -/
  noFileUri : Bool := false

/-- ハンドルから、上限を 1 バイト超えるところまで読む。終わりのない入力でも必ず止まる。 -/
partial def readBounded (h : IO.FS.Stream) (acc : ByteArray := .empty) : IO ByteArray := do
  if acc.size > fileSizeLimit then return acc
  let chunk ← h.read (min 65536 (fileSizeLimit + 1 - acc.size)).toUSize
  if chunk.isEmpty then return acc
  readBounded h (acc ++ chunk)

/-- ストリームを上限まで読み、UTF-8 の文字列にして末尾の空白を除く。読めないときは例外にする。 -/
def readText (path : String) (h : IO.FS.Stream) : IO String := do
  let bytes ← readBounded h
  if bytes.size > fileSizeLimit then
    throw (IO.userError s!"{path} は {fileSizeLimit} バイトを超えるので読まない")
  let some content := String.fromUTF8? bytes
    | throw (IO.userError s!"{path} は UTF-8 ではない")
  return content.trimAsciiEnd.toString

/-- 値が `file://` で始まるときはファイルを読み、末尾の空白を除いた中身を返す。
`file://` の後が空か、`file://` を拒否しているか、同一コマンドで `file:///dev/stdin` を 2 度以上使ったときは
終了コード 252 にする。`file:///dev/stdin` のほかは通常のファイルだけを読み、デバイス、FIFO、ディレクトリと、
`fileSizeLimit` を超える内容は例外（終了コード 255）にする。 -/
def readValue (raw : String) (ctx : ReadContext := {}) : IO (Except CliError String) := do
  if raw.startsWith "file://" then
    if ctx.noFileUri then
      return .error (usageError "file:// の値は --no-file-uri か RITSURYO_NO_FILE_URI で無効にしている")
    let path := (raw.drop 7).toString
    if path.isEmpty then
      return .error (usageError "file:// の後にパスがない")
    if path == "/dev/stdin" then
      if let some ref := ctx.stdinUsed then
        if ← ref.get then
          return .error (usageError "file:///dev/stdin は 1 回の実行で 1 度しか使えない")
        ref.set true
      return .ok (← readText path (← IO.getStdin))
    let info ← try System.FilePath.metadata path
      catch e => throw (IO.userError s!"{path} を読めない: {e}")
    -- 種類は開く前に確かめる。FIFO は開くだけで止まることがある。
    let .file := info.type
      | throw (IO.userError s!"{path} は通常のファイルではない")
    let handle ← try IO.FS.Handle.mk path .read
      catch e => throw (IO.userError s!"{path} を読めない: {e}")
    return .ok (← readText path (IO.FS.Stream.ofHandle handle))
  else return .ok raw

/-- コマンドライン引数の並び（インライン JSON 配列、`file://`、または通常のトークン列）を解析して検証する。 -/
def fromCli (p : Param) (values : List String) (ctx : ReadContext := {}) :
    IO (Except CliError Json) := do
  match p.type with
  | .enumList _ | .structList _ =>
    if let [raw] := values then
      if raw.startsWith "file://" || (raw.trimAsciiStart.toString.startsWith "[") then
        match ← readValue raw ctx with
        | .error e => return .error e
        | .ok content =>
          return match Json.parse content with
            | .ok j => checkValue p j
            | .error e => .error (usageError s!"--{p.name} の JSON を解析できない: {e}")
  | _ => pure ()
  match p.type with
  | .flag =>
    if values.isEmpty then return .ok (.bool true)
    else return .error (usageError s!"--{p.name} は値を取らない")
  | .enumList _ =>
    if values.isEmpty then return .error (usageError s!"--{p.name} に値がない")
    return checkValue p (.arr (values.toArray.map .str))
  | .structList _ =>
    if values.isEmpty then return .error (usageError s!"--{p.name} に値がない")
    let mut items : Array Json := #[]
    for raw in values do
      let some j := parseShorthand raw | return .error (usageError
        s!"--{p.name} の {items.size + 1} 番目の shorthand 構文を解析できない")
      items := items.push j
    return checkValue p (.arr items)
  | _ =>
    match values with
    | [v] =>
      match ← readValue v ctx with
      | .ok content => return checkValue p (.str content)
      | .error e => return .error e
    | [] => return .error (usageError s!"--{p.name} に値がない")
    | _ => return .error (usageError s!"--{p.name} は値を 1 つだけ取る")

/-- `scan` の結果。グローバルオプション、位置引数（コマンド名・サブコマンド名・`help`）、
`--name` とその後に続く値の並びの組。 -/
structure RawArgs where
  globals : Globals := {}
  positionals : Array String := #[]
  params : Array (String × List String) := #[]

/-- `--` で始まる引数か、`-h` か。 -/
def isOption (s : String) : Bool :=
  s.startsWith "--" || s == "-h"

/-- 引数を先頭から読み、グローバルオプション、位置引数、`--name value...` の組に分ける。
`--name` の値は、次のオプションの手前までのすべてになる。`--name=value` の形は、空白で区切る書き方を案内して拒否する。 -/
partial def scan (args : List String) (acc : RawArgs) : Except CliError RawArgs :=
  match args with
  | [] => .ok acc
  | "--output" :: v :: rest =>
    let fmt := match v with
      | "json" => some OutputFormat.json
      | "text" => some .text
      | "table" => some .table
      | _ => none
    match fmt with
    | some f =>
      let globals := { acc.globals with output := f, outputGiven := true }
      scan rest { acc with globals }
    | none => .error (usageError s!"--output には json | text | table を渡す（{v} は使えない）")
  | ["--output"] => .error (usageError "--output に値がない")
  | "--debug" :: rest => scan rest { acc with globals := { acc.globals with debug := true } }
  | "--version" :: rest => scan rest { acc with globals := { acc.globals with version := true } }
  | "--describe" :: rest => scan rest { acc with globals := { acc.globals with describe := true } }
  | "--help" :: rest | "-h" :: rest =>
    scan rest { acc with globals := { acc.globals with help := true } }
  | "--no-file-uri" :: rest =>
    scan rest { acc with globals := { acc.globals with noFileUri := true } }
  | a :: rest =>
    if isOption a && a.contains '=' then
      let name := (a.takeWhile (fun c => c != '=')).toString
      let value := (a.drop (name.length + 1)).toString
      .error (usageError (s!"{name}=<値> の形は使えない。" ++
        s!"{name} {if value.isEmpty then "<値>" else value} のように空白で区切って渡す"))
    else if isOption a then
      let values := rest.takeWhile (!isOption ·)
      let param := ((a.drop 2).toString, values)
      scan (rest.drop values.length) { acc with params := acc.params.push param }
    else scan rest { acc with positionals := acc.positionals.push a }

/-- 条件に書いた値と、渡された値が同じか。条件に使うのは文字列と真偽値だけなので、ほかは等しくないとする。 -/
def sameScalar : Json → Json → Bool
  | .str a, .str b => a == b
  | .bool a, .bool b => a == b
  | _, _ => false

/-- 条件のパラメータの値（渡されていなければ既定値）が、条件の値のどれかに当たるか。 -/
def Condition.holds (c : Condition) (s : Subcommand) (a : Args) : Bool :=
  let given := a.get? (pascalCase c.param)
  let value := given.orElse fun _ => (s.params.find? fun p => p.name == c.param).bind (·.default)
  match value with
  | some v => c.values.any (sameScalar v)
  | none => false

/-- 明示して渡されたパラメータが、ほかのパラメータの値の下で使われるものかを確かめる。
使われないものは黙って捨てずに終了コード 252 の誤りにする。 -/
def checkApplies (s : Subcommand) (a : Args) : Except CliError Unit :=
  for p in s.params do
    if (a.get? p.key).isSome then
      if let some c := p.appliesWhen.find? fun c => !c.holds s a then
        let values := " | ".intercalate (c.values.map fun
          | .bool b => toString b
          | v => v.scalarText)
        throw (usageError s!"--{p.name} は --{c.param} が {values} のときだけ使える")

/-- サブコマンドの `Param` に照らして、コマンドラインの値を `Args` にする。
同じパラメータを 2 度渡したときは後の値を使い、最後に必須のパラメータがそろっているかと、
渡されたパラメータがどれも使われるもの（`checkApplies`）かを確かめる。 -/
def bindParams (s : Subcommand) (raw : RawArgs) : IO (Except CliError Args) := do
  let fromEnv := match ← IO.getEnv "RITSURYO_NO_FILE_URI" with
    | none | some "" | some "0" => false
    | some _ => true
  let ctx : ReadContext :=
    { stdinUsed := some (← IO.mkRef false), noFileUri := raw.globals.noFileUri || fromEnv }
  let mut values : Array (String × Json) := #[]
  for (name, vs) in raw.params do
    let (p?, negated) : Option Param × Bool :=
      match s.params.find? (·.name == name) with
      | some p => (some p, false)
      | none =>
        -- 真偽値のパラメータは --no-<name> で false にできる。
        if name.startsWith "no-" then
          match s.params.find? (fun (p : Param) => p.name == (name.drop 3).toString) with
          | some p => match p.type with
            | .flag => (some p, true)
            | _ => (none, false)
          | none => (none, false)
        else (none, false)
    match p? with
    | none => return .error (usageError s!"--{name} は {s.name} のパラメータではない")
    | some p =>
      let v : Except CliError Json ← if negated then
          pure (if vs.isEmpty then Except.ok (Json.bool false)
            else Except.error (usageError s!"--no-{p.name} は値を取らない"))
        else fromCli p vs ctx
      match v with
      | .ok v' => values := (values.filter (·.1 != p.key)).push (p.key, v')
      | .error e => return .error e
  for p in s.params do
    if p.required && !(values.any (·.1 == p.key)) then
      return .error (usageError s!"--{p.name} は必須")
  let args : Args := ⟨values⟩
  return (checkApplies s args).map fun _ => args

/-- 位置引数（末尾の `help` を除いたもの）をコマンド表に照らし、`help` を出す階層を決める。 -/
def helpTarget (commands : List Command) (path : List String) : Except CliError Invocation := do
  match path with
  | [] => pure (.help [])
  | c :: rest =>
    let some cmd := commands.find? (·.name == c)
      | throw (usageError s!"コマンド {c} はない。ritsuryo help で一覧を出す")
    match rest with
    | [] => pure (.help [c])
    | s :: rest =>
      if (cmd.subcommands.find? (·.name == s)).isNone then
        throw (usageError s!"サブコマンド {s} はない。ritsuryo {c} help で一覧を出す")
      match rest with
      | [] => pure (.help [c, s])
      | extra :: _ => throw (usageError s!"位置引数 {extra} は受け付けない")

/-- 引数の全体を解析し、グローバルオプションと、するべきこと（`Invocation`）を返す。
位置引数をコマンド表に照らしてコマンドとサブコマンドを決め、`--describe`、`help`、`--version` を先に扱う。
この 3 つは、互いにも、計算のパラメータやほかのグローバルオプションとも併用できない。 -/
def parse (commands : List Command) (argv : List String) :
    IO (Except CliError (Globals × Invocation)) := do
  match scan argv {} with
  | .error e => return .error e
  | .ok raw =>
    let g := raw.globals
    if g.describe then
      let [c, s] := raw.positionals.toList | return .error (usageError
        "--describe はコマンドとサブコマンドを指定して使う")
      let some cmd := commands.find? (·.name == c) | return .error (usageError
        s!"コマンド {c} はない。ritsuryo help で一覧を出す")
      let some sub := cmd.subcommands.find? (·.name == s) | return .error (usageError
        s!"サブコマンド {s} はない。ritsuryo {c} help で一覧を出す")
      if !raw.params.isEmpty || g.version || g.debug || g.help || g.noFileUri then
        return .error (usageError ("--describe は計算パラメータ、--version、--debug、--help、" ++
          "--no-file-uri と併用できない"))
      if let .json := g.output then
        return .ok (g, .describe cmd sub)
      return .error (usageError "--describe の出力形式は JSON のみ")
    let path := raw.positionals.toList
    let helpWord := path.getLast? == some "help"
    let alone := raw.params.isEmpty && !g.debug && !g.outputGiven && !g.noFileUri
    if g.version then
      if !path.isEmpty || g.help || !alone then
        return .error (usageError "--version はほかの引数と併用できない")
      return .ok (g, .version)
    if g.help || helpWord then
      if !alone then
        return .error (usageError "help、--help、-h は計算パラメータやほかのオプションと併用できない")
      return (helpTarget commands (if helpWord then path.dropLast else path)).map fun i => (g, i)
    match path with
    | [] =>
      match raw.params[0]? with
      | some (name, _) =>
        return .error (usageError s!"不明なオプション --{name}。ritsuryo help で一覧を出す")
      | none =>
        return .error (usageError "コマンドがない。ritsuryo help で一覧を出す")
    | c :: rest =>
      match commands.find? (·.name == c) with
      | none => return .error (usageError s!"コマンド {c} はない。ritsuryo help で一覧を出す")
      | some cmd =>
        match rest with
        | [] => return .error (usageError s!"サブコマンドがない。ritsuryo {c} help で一覧を出す")
        | s :: rest' =>
          match cmd.subcommands.find? (·.name == s) with
          | none =>
            return .error (usageError s!"サブコマンド {s} はない。ritsuryo {c} help で一覧を出す")
          | some sub =>
            match rest' with
            | [] =>
              match ← bindParams sub raw with
              | .ok args => return .ok (g, .run cmd sub args)
              | .error e => return .error e
            | extra :: _ => return .error (usageError s!"位置引数 {extra} は受け付けない")

end Ritsuryo.Cli
