"""リポジトリのファイルの書式、禁止記号、版数整合を検査する。

git が追跡するファイル（と追跡前の新しいファイル）について、末尾の改行、行末の空白を検査し、
Lean のファイルではタブ文字と、ドキュメントコメント（/-- ... -/ と /-! ... -/）の外で
100 文字を超える行を検査する。Markdown では U+2014（em dash）を禁止し、リポジトリ内の
5 ファイル間のパッケージ版数と Lean ツールチェーン版数の一致も検査する。
"""

import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SUFFIXES = (".lean", ".md", ".py", ".nix", ".toml", ".yml", ".json")
MAX_LEAN_LINE = 100
PACKAGE_NAME = "ritsuryo"


def tracked_files() -> list[str]:
    """検査するファイル。git の追跡下と、.gitignore に当たらない未追跡のファイルのうち、対象の拡張子のもの。"""
    out = subprocess.run(
        [
            "git",
            "-C",
            str(ROOT),
            "ls-files",
            "--cached",
            "--others",
            "--exclude-standard",
        ],
        check=True,
        capture_output=True,
        text=True,
    ).stdout
    return [f for f in out.splitlines() if f.endswith(SUFFIXES) or f == "Makefile"]


def lean_doc_exempt_lines(lines: list[str]) -> set[int]:
    """文字単位スキャナで、ドキュメントコメント（/-- または /-!）のみからなる行番号（1 始まり）を返す。"""
    exempt: set[int] = set()
    depth = 0
    outer_is_doc = False
    in_string = False

    for line_no, line in enumerate(lines, 1):
        j = 0
        n = len(line)
        saw_doc = depth > 0 and outer_is_doc
        saw_non_doc = False

        while j < n:
            if depth > 0:
                if outer_is_doc:
                    saw_doc = True
                elif not line[j].isspace():
                    saw_non_doc = True
                if line[j : j + 2] == "/-":
                    depth += 1
                    j += 2
                    continue
                if line[j : j + 2] == "-/":
                    depth -= 1
                    if depth == 0:
                        outer_is_doc = False
                    j += 2
                    continue
                j += 1
                continue

            if in_string:
                saw_non_doc = True
                if line[j] == "\\" and j + 1 < n:
                    j += 2
                    continue
                if line[j] == '"':
                    in_string = False
                j += 1
                continue

            if line[j : j + 2] == "--":
                if any(not ch.isspace() for ch in line[j:]):
                    saw_non_doc = True
                break

            if line[j : j + 2] == "/-":
                is_doc = (j + 2 < n and line[j + 2] == "!") or (
                    j + 2 < n
                    and line[j + 2] == "-"
                    and (j + 3 == n or line[j + 3] != "-")
                )
                depth = 1
                outer_is_doc = is_doc
                if is_doc:
                    saw_doc = True
                    j += 3
                else:
                    saw_non_doc = True
                    j += 2
                continue

            if line[j] == '"':
                saw_non_doc = True
                in_string = True
                j += 1
                continue

            if line[j] == "'" and (
                j == 0 or not (line[j - 1].isalnum() or line[j - 1] == "_")
            ):
                if j + 2 < n and line[j + 1] != "\\" and line[j + 2] == "'":
                    saw_non_doc = True
                    j += 3
                    continue
                if j + 3 < n and line[j + 1] == "\\" and line[j + 3] == "'":
                    saw_non_doc = True
                    j += 4
                    continue

            if not line[j].isspace():
                saw_non_doc = True
            j += 1

        if saw_doc and not saw_non_doc:
            exempt.add(line_no)

    return exempt


def check(rel_path: str) -> list[str]:
    """1 つのファイルの問題を「パス:行: 内容」の文字列の並びで返す。"""
    problems: list[str] = []
    full_path = ROOT / rel_path
    text = full_path.read_text(encoding="utf-8")
    if text and not text.endswith("\n"):
        problems.append(f"{rel_path}: missing final newline")
    lines = text.splitlines()
    exempt = lean_doc_exempt_lines(lines) if rel_path.endswith(".lean") else set()
    for i, line in enumerate(lines, 1):
        if line != line.rstrip():
            problems.append(f"{rel_path}:{i}: trailing whitespace")
        if rel_path.endswith(".md") and "\u2014" in line:
            problems.append(f"{rel_path}:{i}: forbidden em dash (U+2014)")
        if rel_path.endswith(".lean"):
            if "\t" in line:
                problems.append(f"{rel_path}:{i}: tab character")
            if len(line) > MAX_LEAN_LINE and i not in exempt:
                problems.append(f"{rel_path}:{i}: line longer than {MAX_LEAN_LINE}")
    return problems


def check_versions() -> list[str]:
    """5 ファイル間のパッケージ版数と、lean-toolchain と README バッジ版数の一致を検査する。"""
    problems: list[str] = []
    lake_text = (ROOT / "lakefile.toml").read_text(encoding="utf-8")
    m = re.search(r'^version = "([0-9]+\.[0-9]+\.[0-9]+)"$', lake_text, re.MULTILINE)
    if not m:
        return ['lakefile.toml: missing version = "X.Y.Z"']
    version = m.group(1)

    main_text = (ROOT / "Main.lean").read_text(encoding="utf-8")
    if f'def version : String := "{version}"' not in main_text.splitlines():
        problems.append(f"Main.lean: version does not match lakefile.toml ({version})")

    flake_text = (ROOT / "flake.nix").read_text(encoding="utf-8")
    if not re.search(
        rf'^\s*version = "{re.escape(version)}";$', flake_text, re.MULTILINE
    ):
        problems.append(f"flake.nix: version does not match lakefile.toml ({version})")

    toolchain_raw = (ROOT / "lean-toolchain").read_text(encoding="utf-8").strip()
    tm = re.fullmatch(
        r"leanprover/lean4:(v[0-9]+\.[0-9]+\.[0-9]+(?:-[A-Za-z0-9._-]+)?)",
        toolchain_raw,
    )
    lean_ver = tm.group(1) if tm else None
    if lean_ver is None:
        problems.append(f"lean-toolchain: unexpected format {toolchain_raw!r}")

    for readme in ("README.md", "README-ja.md"):
        rtext = (ROOT / readme).read_text(encoding="utf-8")
        if f"{PACKAGE_NAME} {version}" not in rtext.splitlines():
            problems.append(f"{readme}: missing '{PACKAGE_NAME} {version}' line")
        if f"/releases/download/v{version}/" not in rtext:
            problems.append(f"{readme}: missing '/releases/download/v{version}/' URL")
        if lean_ver is not None and f"Lean-{lean_ver}-blue" not in rtext:
            problems.append(
                f"{readme}: Lean badge does not match lean-toolchain ({lean_ver})"
            )

    return problems


def main() -> int:
    """全ファイルと版数整合を検査して問題を標準エラーに出し、問題があれば 1 を返す。"""
    problems = [p for f in tracked_files() for p in check(f)]
    problems.extend(check_versions())
    for p in problems:
        print(p, file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
