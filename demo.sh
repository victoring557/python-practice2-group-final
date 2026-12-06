#!/usr/bin/env bash
# Live demo for the group presentation (about 90 seconds).
# Usage: ./demo.sh          waits for Enter between steps, so you can talk
#        ./demo.sh --fast   no waiting (for a quick check or a recording)
# Needs the venv from the README to be active, or set PYTHON=/path/to/python.

cd "$(dirname "$0")" || exit 1
export PYTHONPATH=src
PYTHON="${PYTHON:-python}"
FAST=0
[ "$1" = "--fast" ] && FAST=1

# reports and the converted file go in a temp folder, the repo stays unchanged
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

step() {
    echo
    echo "=============================================================="
    echo "STEP $1: $2"
    echo "=============================================================="
    if [ "$FAST" -eq 0 ]; then
        read -r -p "(press Enter to run) " _
    fi
    echo "\$ $3"
}

step 1 "Bad data: find the invalid rows" \
    "python -m budget_manager check data/sample_invalid.csv"
$PYTHON -m budget_manager check data/sample_invalid.csv
echo "exit code: $?   (1 means problems were found)"

step 2 "Good data: overview, monthly summary, category ranking" \
    "python -m budget_manager analyse data/sample_valid.csv"
$PYTHON -m budget_manager analyse data/sample_valid.csv

step 3 "Filter by month and category" \
    "python -m budget_manager filter data/sample_valid.csv --month 2026-10 --category food"
$PYTHON -m budget_manager filter data/sample_valid.csv --month 2026-10 --category food

step 4 "Filter by currency (new in the final version)" \
    "python -m budget_manager filter data/sample_valid.csv --currency USD"
$PYTHON -m budget_manager filter data/sample_valid.csv --currency USD

step 5 "Export the reports and check the input file is untouched" \
    "python -m budget_manager export data/sample_valid.csv --out-dir <temp folder>"
BEFORE="$(cksum < data/sample_valid.csv)"
$PYTHON -m budget_manager export data/sample_valid.csv --out-dir "$WORK/reports"
echo
echo "\$ head -4 monthly_summary.csv"
head -4 "$WORK/reports/monthly_summary.csv"
echo
echo "\$ head -3 category_ranking.csv"
head -3 "$WORK/reports/category_ranking.csv"
AFTER="$(cksum < data/sample_valid.csv)"
if [ "$BEFORE" = "$AFTER" ]; then
    echo; echo "Input file unchanged: yes"
else
    echo; echo "Input file unchanged: NO (something is wrong)"
fi

step 6 "Convert the Practice 1 JSON file and check it" \
    "python -m budget_manager from-json data/practice1_transactions.json <temp>/converted.csv"
$PYTHON -m budget_manager from-json data/practice1_transactions.json "$WORK/converted.csv"
$PYTHON -m budget_manager check "$WORK/converted.csv"

step 7 "Run the tests" \
    "python -m pytest -q"
$PYTHON -m pytest -q

echo
echo "Demo finished."
