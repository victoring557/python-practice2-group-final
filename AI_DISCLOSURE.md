# AI disclosure

This repo is the group final version. It starts from my individual Practice 2 repo (commit 47f1d41), so the section below (written for that version) still applies to everything that came from it. The extra changes in this version are described right after.

## What was added for the group version

Grok Bot (the same assistant) made these changes: the `--currency` option in `analysis.py` and `cli.py`, the help examples in `cli.py`, the 3 new tests, `demo.sh`, `Makefile`, `docs/demo_output.txt`, `CHANGES.md` and the new README section. I asked for them to prepare the presentation, and the comparison table and the "why we chose it" paragraph are for our group to fill in and decide.

One more example I checked:

- Input: `python -m budget_manager filter data/sample_valid.csv --currency USD`, and the same with `--currency eur`.
- Expected: for USD only T015 (expense 12.00) and T016 (income 200.00), with USD-only totals (income 200.00, expenses 12.00, balance 188.00). For `eur` an error and exit code 1, because currencies are 3 capital letters.
- Actual: both matched. `test_filter_currency` and `test_filter_currency_output` check this.

---

# Individual version (original text)

I used an AI coding assistant (Grok Bot) on this practice. It wrote most of the code, the tests and the docs, starting from my Practice 1 rules and the assignment brief.

## 1. Tool and files

The tool was Grok Bot. It generated or edited:

- `src/budget_manager/loader.py`, `analysis.py`, `adapter.py`, `cli.py` and `models.py`
- `tests/conftest.py`, `tests/test_loader.py`, `tests/test_analysis.py` and `tests/test_cli.py`
- `data/sample_valid.csv`, `data/sample_invalid.csv`, `data/practice1_transactions.json` and the files in `example_reports/`
- a first draft of `README.md`, `DESIGN.md` and this file

## 2. Why I used it and what I did

I used it mainly to get the pandas code and the tests done faster. The Practice 1 rules are mine: the six-column schema, the id format, the allowed kinds and categories, amounts greater than 0 with at most 2 decimals, and 3-letter currencies. I also went through the brief and decided what the program had to do. After that I reviewed the code, ran the README commands and the tests, and checked the sample totals myself.

## 3. Two examples I checked

**Example 1: N/A in the exported ranking file.**

- Input: `python -m budget_manager export data/sample_valid.csv --out-dir example_reports`, then reading `category_ranking.csv` with pandas. In the sample, GBP only has income, so there are no GBP expenses.
- Expected: `share_of_expenses_pct` for GBP should be the text `N/A`.
- Actual: the file itself was correct (`GBP,1,(no expenses),0.00,0.00,N/A`), but `pd.read_csv` turned `N/A` into a missing value (`NaN`).
- Correction: the test `test_export_read_back` now reads the file with `keep_default_na=False`. After that the GBP cell stays `"N/A"`, and the EUR rent share is 76.63.

**Example 2: September totals.**

- Input: `data/sample_valid.csv`, currency EUR, month 2026-09.
- Expected: income 2150.00, expenses 959.60, balance 1190.40. I added the September EUR rows up with Python's `csv` module and `Decimal`, not with pandas.
- Actual: `monthly_summary` gave the same three numbers. The first printed table had a leftover `kind` label above the columns, and some percentages showed up as `4.6` and `100.0` instead of `4.60` and `100.00`.
- Correction: `sum_by_kind` now clears that column name, and `two_decimals` in `cli.py` formats the numbers. `test_monthly_summary` checks these values.

## How the main parts work

**Monthly grouping.** After a row passes validation I add a `month` column from the date, like `2026-09`. I then group by currency and month, sum income and expenses separately, and the balance is income minus expenses. A month with no transactions is left out. 30 September and 1 October go into different months, which is what `test_month_boundary` checks.

**Category percentage.** I only use expense rows and add them up per currency and category. The denominator is the total expenses of that same currency (or of the filtered rows, if a filter was used). The share is the category total divided by that denominator, times 100, rounded to 2 decimals. If the denominator is 0 I show `N/A`. A currency with no expenses gets one `(no expenses)` line so this is visible.

**Invalid rows.** The CSV is read as text. Each of the six columns is checked against the rules in the README. A row can have more than one problem, and all of them are listed with the row number (row 1 is the header). If two rows share an id I reject both, because I can't tell which one is right. Invalid rows are printed and left out of the analysis. The original file is never changed.
