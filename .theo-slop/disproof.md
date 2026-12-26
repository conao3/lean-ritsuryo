# Stage 2 independent disproof

Auditor commit `81c0da6dfaed6dab4f82e51d33a9a864abefb0b3` on base `d4a84a673429071ed0142ef3591284b8376cf794`

4 survived, 3 disproved, 0 vetoed. No workflow action lock needed.

GitHub API review at the pinned commit. Cloud session limit prevented local setup, builds and test reruns. Timings and output equality come from Stage 1. Ratios were recalculated from raw pairs using the paired log interval in 10wh.md. Fixed run order can bias the estimate.

Preserve all 1,053 distinct Lean declarations and all 17 CLI command paths, flags, parameters and output contracts in api-surface.before.txt. Ritsuryo.lean publicly imports Cli.Core and Period.Proofs.Civil. Experiments separately exports BasicDeduction2025. No candidate touches a timeout or cancellation victim sleep. No source, test or workflow edits.

## S1 Optimized Python drops value checks (survived)

`scripts/test_cli.py:765-783`

Makefile:10 and release.yml:219 use ordinary Python, so the baseline can pass legitimately. With -O or PYTHONOPTIMIZE, all five assert statements disappear. The inline and file invoices share expected_invoice at lines 499-502. Valid JSON with the wrong total can reach h.record(name, True) in both cases. The explicit stdin comparison at 827 cannot cover those paths. Preserve all schema, value, rate and metadata checks with explicit failure reporting.

## S2 Line comment guard always succeeds (survived)

`scripts/lint.py:81-84`

In lean_doc_exempt_lines, reaching this slice means its first character is a non-space hyphen, even after indentation or a closed doc block. String and open block states are handled earlier. Remove only the any test. Keep saw_non_doc = True and break, since a doc followed by -- must still fail the exemption at 124 used by the length check at 147.

## S3 Decimal width is checked twice (survived)

`Ritsuryo/Cli/Core.lean:288-302`

The same immutable input is split on the same delimiter after validDecimal succeeds. In the two-part arm f.length must be 1. Thus 2 yields 20, 1.8 yields 18 and 1.80 fails before this arm. Only the inner width fallback is dead. Keep both public definitions, the outer guard and conversions. Core:310,343 uses validation separately and Cli/Tax.lean:325 parses special rates, exercised by test_cli.py:276,529. No parser redesign or speed claim.

## S4 Month and year proof branches match (disproved)

`Ritsuryo/Period/Proofs/Civil.lean:143-156`

The tactic bodies match, but each proves a distinct constructor case. Impl.lean:44-45 uses n versus 12*n months. Civil138to143.lean:87-88 uses naive month addition versus direct year arithmetic. Both need the specialized hlm and hv. expiryFromStart_spec at Civil:162 consumes the public theorem and Proofs/Age.lean uses the years result. Tests/Period.lean exercises both. Sharing tactics would be cosmetic and has no verified elaboration benefit.

## S5 Elan installation steps match (disproved)

`.github/workflows/release.yml:106-120,201-215`

Byte comparison confirms identical 15-line steps. The check job needs Elan before tagging and build-binaries checks out the tag on separate matrix runners. Neither inherits the other installation or GITHUB_PATH. A helper would still need both invocations and retain every platform digest check. No wasted job or verified gain.

## S6 The stdin comment repeats the test (disproved)

`scripts/test_cli.py:815-823`

The comment also marks the transition from rejected inputs to stdin cases including stdin_twice. The piped case uses stdin_text, checks exit status, empty stderr and total 143 explicitly, even under optimization. Removing a short section marker has no demonstrated benefit.

## S7 Adjacent pairs share a tax value (survived)

`TaxCliffs.lean:16-20`

Tax is pure (BasicDeduction2025.lean:81-82). Seed before with tax 0 0. On each iteration after = tax (income + 1) 0 becomes the next before unconditionally, including non-hits. This preserves largeJump at 103-104 and all 25,000,001 pairs through 25,000,000 -> 25,000,001. Retain the >= 1000 difference, row order, deduction and net loss. Keep public largeJump, largeJump_sound and certified_jumps intact. scripts/test_tax_cliffs.py:8-20 checks only income and loss for eight rows, so also compare complete CSV as in 10wh.md. Recomputed from ten fixed-order pairs, minimum 1.690446x, geometric mean 1.951566x, lower 95% endpoint 1.809847x. This qualifies for tax-cliffs alone.

## Additional CI evidence

Separate from S1-S7, ci-wins.md qualifies for the two warm basis-report invocations only. Makefile:7 builds the target first. BasisReport.lean:14-28 embeds both results at compile time. Direct execution at lines 12-13 must preserve --check and the docs/basis.md diff. Ten pairs give 4.560819x geometric mean and 0.349151595 s median saving. No whole-job estimate or cache change is justified.
