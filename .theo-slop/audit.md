# Stage 1 audit

Base `d4a84a673429071ed0142ef3591284b8376cf794`. All 7 findings await independent review. No deletions proposed for this stage.

Full-file scan of 69 Lean and 5 Python files including generated sources, plus Makefile, Nix, TOML and all workflows. Python AST and five-line duplicate windows supplement native checks.

No unconditional pass in normal test mode, redundant wrapper, dead legacy path or fixed sleep identified. Generated tables, statutory quotations and independent specification implementations are intentional.

## Baseline

Each of the three test commands passed ten times with identical stdout across repetitions. Median wall times were 0.317 s for Lake, 0.767 s for the CLI and 0.684 s for the exhaustive tax check. See `baseline.json` for commands, samples and exit codes. The VM uses the pinned Lean distribution directly. Nix and leankeel are unavailable.

The API snapshot lists compiled Ritsuryo declarations and types using the project's `ritsuryoConstants` filter, including constructors and some generated lemmas. It excludes test modules and the audit implementation. The CLI section lists command paths and parameter names from help and `--describe`.

## Findings

### S1 Optimized Python drops value checks

`scripts/test_cli.py:765-783` (test bug)

With the expected invoice total changed in memory from 143 to 144, normal Python reports 188 passes and 2 failures (exit 1). Python -O removes the assertions and reports 190 passes (exit 0). Use explicit comparisons if optimized runs are supported.

### S2 Line comment guard always succeeds

`scripts/lint.py:81-84` (redundant condition)

The slice starts with two hyphens, so any non-whitespace test succeeds on its first character. Check ordinary and indented comments against lean_doc_exempt_lines.

### S3 Decimal width is checked twice

`Ritsuryo/Cli/Core.lean:288-302` (redundant condition)

validDecimal already requires exactly one fractional digit. After its guard, parseTenths splits the same string again and repeats that length check. Compare integer, one-digit and two-digit fractional inputs.

### S4 Month and year proof branches match

`Ritsuryo/Period/Proofs/Civil.lean:143-156` (duplicated logic)

Both branches use the same six tactics with hlm and hv. Verify a shared branch against both constructor goals with Lean before consolidation.

### S5 Elan installation steps match

`.github/workflows/release.yml:106-120,201-215` (duplicated logic)

The target selection, digest check and installer commands are identical. Each isolated runner needs its own installation. Compare both blocks byte for byte before considering a shared script.

### S6 The stdin comment repeats the test

`scripts/test_cli.py:815-823` (repetitive comment)

The comment names the pipe and URI already present in the invocation and test label. The test checks real output and remains useful.

### S7 Adjacent pairs share a tax value

`TaxCliffs.lean:16-20` (duplicated computation)

largeJump at Ritsuryo/Experiments/BasicDeduction2025.lean:103-104 computes both endpoints. The next pair reuses the same income as its lower endpoint. See 10wh.md for the full-range comparison.

## Mutation coverage

`make audit` reports zero holes. Some clauses in all four audit modules kill no mutants in this sample. This alone cannot establish that a clause is vacuous.
