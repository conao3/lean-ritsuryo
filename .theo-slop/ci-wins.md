# CI execution time

## One measured saving

The median paired saving is 0.349151595 seconds per warm check in Codex Cloud. This measures execution only. GitHub runner times may differ.

Makefile line 7 builds basis-report. Lines 12 and 13 invoke Lake twice more. A runs lake exe basis-report --check and lake exe basis-report. B runs .lake/build/bin/basis-report --check and .lake/build/bin/basis-report. Both processes exit zero in each pair, the check prints nothing and each report matches docs/basis.md byte for byte. Python perf_counter_ns covers both subprocesses through stdout capture, excluding the comparison. The suggested substitution keeps the existing diff and prerequisite build.

| Pair | A (s) | B (s) |
| ---: | ---: | ---: |
| 1 | 0.393850212 | 0.073986774 |
| 2 | 0.389658168 | 0.096496924 |
| 3 | 0.476335674 | 0.093411322 |
| 4 | 0.394038247 | 0.085271821 |
| 5 | 0.442595533 | 0.080714508 |
| 6 | 0.383203107 | 0.101612015 |
| 7 | 0.656245926 | 0.190344370 |
| 8 | 0.495078524 | 0.113347203 |
| 9 | 0.412940477 | 0.076518312 |
| 10 | 0.467006275 | 0.102079659 |

## Workflow coverage

- ci.yml cancels superseded PR runs by ref and sets a 45 minute timeout. The isolated Nix package build checks a restricted source set. The mutation audit has separate targets.
- holidays.yml has a 30 minute timeout. Generation precedes verification. Neither Nix workflow configures a persistent runner cache for the Nix store or Lake. Remote cache savings are unmeasured.
- release.yml serializes dispatches and sets 10 or 45 minute timeouts on every job. Both Elan setup blocks download checked binaries. The version gate runs before tagging and the platform jobs package the tag. No explicit toolchain cache is configured.
- No Cargo build step, forced single-job setting or explicit CI tool compilation step appears in the workflows. The dev shell includes leankeel through a flake input. All uses entries reference release tags.

WORKFLOW_ACTIONS_LOCK_NEEDED: no
