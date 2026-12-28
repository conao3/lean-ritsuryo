<p align="center">
  <img src="docs/assets/banner.png" alt="ritsuryo: Japanese statutory computation, with proofs" width="880">
</p>

<p align="center"><strong>Japanese statutory computation, with proofs</strong></p>

<p align="center">
  <a href="https://github.com/conao3/lean-ritsuryo/releases/latest"><img src="https://img.shields.io/github/v/release/conao3/lean-ritsuryo" alt="Latest release"></a>
  <a href="https://github.com/conao3/lean-ritsuryo/actions/workflows/ci.yml"><img src="https://github.com/conao3/lean-ritsuryo/actions/workflows/ci.yml/badge.svg?branch=master" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/conao3/lean-ritsuryo" alt="License: Apache-2.0"></a>
  <a href="lean-toolchain"><img src="https://img.shields.io/badge/Lean-v4.37.1-blue" alt="Lean v4.37.1"></a>
  <a href="https://github.com/conao3/lean-ritsuryo/stargazers"><img src="https://img.shields.io/github/stars/conao3/lean-ritsuryo?style=flat" alt="GitHub stars"></a>
</p>

<p align="center">
  <a href="#quick-start">Quick start</a> |
  <a href="#covered-provisions">Provisions</a> |
  <a href="#documentation">Docs</a> |
  <a href="#development">Development</a> |
  <a href="#paper">Paper</a> |
  <a href="README-ja.md">日本語</a>
</p>

# ritsuryo

A deadline or tax amount under Japanese law hinges on subtle statutory details: whether the first day counts, which holidays roll a deadline forward, where fractions are dropped, and which tax year's rate applies. `ritsuryo` is a Lean 4 library and standalone CLI that computes Japanese statutory periods and taxes with machine-checked proofs and returns every result alongside the exact legal provisions it rests on.

## Quick start

Download a prebuilt binary (x86_64-linux, aarch64-linux, aarch64-darwin) from [Releases](https://github.com/conao3/lean-ritsuryo/releases), or run with Nix (`nix run github:conao3/lean-ritsuryo -- help`):

```console
$ curl -sSfL https://github.com/conao3/lean-ritsuryo/releases/download/v0.5.1/ritsuryo-x86_64-linux.tar.gz | tar -xz
$ ./ritsuryo --version
ritsuryo 0.5.1
```

Compute a 控訴期間 appeal deadline with its statutory basis in one command:

```console
$ ritsuryo deadline compute-appeal-deadline --served-date 2026-12-15 | jq -c '.Result, .Basis[5]'
{"Deadline":"2027-01-04","Period":"控訴期間","Invariable":true}
{"Law":"民事訴訟法","Article":"第95条第3項","LawId":"408AC0000000109"}
```

| Judgment served on 2026-12-15 | Deadline for 控訴 |
|---|---|
| Before: adding 2 weeks to the date | 2026-12-29, a day on which the period cannot end |
| After: `ritsuryo` | 2027-01-04, rolled past 12/29〜1/3 under 民事訴訟法 第95条第3項 |

## Covered provisions

- **Periods & deadlines**: 民法 第140条〜第143条, 年齢計算ニ関スル法律, 国税通則法 第10条, 民事訴訟法 第95条 / 第285条 / 第313条 / 第332条, 所得税法 第120条
- **Holidays**: 国民の祝日に関する法律 第2条, 第3条 (verified against the Cabinet Office CSV, 1955 to 2027)
- **Income & inheritance tax**: 所得税法 第89条 (with 復興特別所得税 and 防衛特別所得税), 相続税法 第15条 / 第16条, 民法 第900条
- **Consumption, delinquency, interest & penalty tax**: 消費税法 第29条, 消費税法施行令 第70条の10, 国税通則法 第60条 / 第64条 / 第65条〜第68条 / 第118条 / 第119条, 租税特別措置法 第93条 / 第94条

## Key capabilities

- **43 proved properties**: Kernel-checked theorems cover calendar bijections, civil/tax period rules, holiday derivation, progressive tax quick-table equivalence (`@[csimp]`), rounding bounds, and monotonicity, audited with `basis-report --check` and [leanassay](https://github.com/conao3/lean-leanassay).
- **Traceable structured output**: Every subcommand returns `Result`, `Steps`, `Basis` (statute, article, e-Gov `LawId`), `Assumptions`, and `Data` in `json`, `text`, or `table` format.
- **Self-describing AWS-style CLI**: 17 subcommands supporting `--describe` JSON schema introspection and `file://` JSON inputs.
- **Single 3.4 MB binary**: Runs in ~6 ms with ~10 MiB peak memory and zero runtime dependencies beyond libc.

## Documentation

- [CLI reference & examples](docs/cli.md): All 17 subcommands, grammar, `--describe`, output schema, exit codes, and full tax/period/holiday examples.
- [Proofs, architecture & benchmarks](docs/proofs.md): Full 43-theorem table, spec/implementation patterns, experiments, holiday data, and timing measurements.
- [Statutory basis table](docs/basis.md): Generated mapping from every provision to its Lean spec, implementation, and theorems.
- [Statutory interpretation notes](docs/interpretation.md) and [build measurements](docs/measurements.md).

## Development

```console
$ nix develop                # Lean 4.35.0, leankeel, make, python3, hyperfine
$ make check                 # format, lint, holiday data, proofs, tests, basis report, axiom audit
$ make audit                 # mutation audit with leanassay (requires network)
$ nix build                  # build CLI into ./result/bin/ritsuryo
```

## Paper

[Machine-Checked Japanese Statutory Period and Tax Computations in Lean 4](https://aixiv.online/abs/2611.00464) (aiXiv:2611.00464):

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

[Apache-2.0](LICENSE)
