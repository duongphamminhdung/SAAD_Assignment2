#!/usr/bin/env python3
"""Summarize YCSB result CSVs into markdown tables.

Reads every results/<db>_results.csv (schema: db,nodes,workload,rep,section,metric,value),
averages the run-phase metrics across reps for each (db, nodes, workload) cell, and
prints one markdown table per database. Usage:

    python3 analysis/summarize_results.py            # print tables
    python3 analysis/summarize_results.py > out.md   # save as report
"""
import csv
import glob
import os
import statistics
import sys

RESULTS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "results")

# ((section, metric), column label) — summary table columns, in order
COLUMNS = [
    (("OVERALL", "Throughput(ops/sec)"), "ops/sec (mean)"),
    (("READ", "AverageLatency(us)"), "READ avg (us)"),
    (("UPDATE", "AverageLatency(us)"), "UPDATE avg (us)"),
    (("INSERT", "AverageLatency(us)"), "INSERT avg (us)"),
    (("SCAN", "AverageLatency(us)"), "SCAN avg (us)"),
    (("READ", "99thPercentileLatency(us)"), "READ p99 (us)"),
    (("UPDATE", "99thPercentileLatency(us)"), "UPDATE p99 (us)"),
]


def load_cells():
    """{(db, nodes, workload): {(section, metric): [values]}} from all *_results.csv."""
    cells = {}
    paths = sorted(glob.glob(os.path.join(RESULTS_DIR, "*_results.csv")))
    if not paths:
        sys.exit(f"no *_results.csv files found in {os.path.normpath(RESULTS_DIR)}")
    for path in paths:
        with open(path, newline="") as f:
            for row in csv.DictReader(f):
                key = (row["db"], int(row["nodes"]), row["workload"])
                metric = (row["section"], row["metric"])
                cells.setdefault(key, {}).setdefault(metric, []).append(float(row["value"]))
    return cells


def mean_or_dash(values, metric):
    vals = values.get(metric)
    return f"{statistics.mean(vals):,.0f}" if vals else "—"


def main():
    cells = load_cells()
    dbs = sorted({db for db, _, _ in cells})
    for db in dbs:
        keys = sorted(k for k in cells if k[0] == db)
        reps = {len(cells[k].get(("OVERALL", "Throughput(ops/sec)"), [])) for k in keys}
        print(f"\n### {db}  ({', '.join(str(n) for n in sorted(reps))} reps per cell)\n")
        header = ["nodes", "workload"] + [label for _, label in COLUMNS]
        print("| " + " | ".join(header) + " |")
        print("|" + "|".join(["---"] * len(header)) + "|")
        for _, nodes, workload in keys:
            values = cells[(_, nodes, workload)]
            cols = [str(nodes), workload] + [mean_or_dash(values, m) for m, _ in COLUMNS]
            print("| " + " | ".join(cols) + " |")
    print()


if __name__ == "__main__":
    main()
