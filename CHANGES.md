# What the final version adds

The starting point is the individual Practice 2 version (commit 47f1d41). Everything that worked there still works, and all 16 of its tests still pass.

## New

- **`--currency` filter.** `filter` now also accepts `--currency USD`. It can be combined with `--month` and `--category`. A value like `eur` gives a clear error.
- **Help text.** `python -m budget_manager --help` now shows example commands, the exit codes and the per-currency rule.
- **`demo.sh` and `Makefile`.** Runs the live demo step by step with the sample data (`./demo.sh` or `make demo`). `--fast` skips the pauses and `--short` runs only the four steps used in the talk. Reports are written to a temp folder, so the repo does not change.
- **`docs/demo_output.txt`.** The output of the demo from a real run, as a backup if the live demo fails.
- **3 more tests** (19 in total): filter by currency in `analysis.py`, and two CLI tests for the currency filter and for `filter` without any option.
- **README.** New section "Final version: how we chose it" with the comparison table for the group.

## Not changed

- Validation rules, the duplicate id decision, the sample data and the example reports.
- The individual repo. This is a separate repo.
