#!/usr/bin/env bash
# Regenerates paper/tables/*.tex and paper/appendix/commands_dedup.txt from
# results/analysis/ (run `python3 analysis/analyze.py` first).
# Does NOT compile anything — see paper/README.md for the LaTeX commands.
set -euo pipefail
cd "$(dirname "$0")/.."
A=results/analysis
P=paper
mkdir -p "$P/tables" "$P/figures" "$P/appendix/inputs"

# 1. Wide tables: analyze.py emits \begin{table}; the IEEE two-column layout
#    needs the full text width, so the paper uses table* copies (source of
#    truth stays results/analysis/*.tex). The generated captions carry no
#    \label, so one is inserted right after the caption for \ref in the text.
#    (awk rather than sed `a\`: portable across BSD and GNU.)
for t in throughput latency; do
  awk -v lbl="tab:$t" '{print} /^\\caption/ {print "\\label{" lbl "}"}' "$A/$t.tex" \
    | sed -e 's/\\begin{table}\[t\]/\\begin{table*}[t]/' -e 's/\\end{table}/\\end{table*}/' \
    > "$P/tables/$t.tex"
done

# 2. Scaling table: results/analysis/scaling.md has no .tex version -> convert.
python3 - <<'PY'
import pathlib
rows = [l for l in open('results/analysis/scaling.md') if l.startswith('|')]
cells = [[c.strip() for c in r.strip().strip('|').split('|')] for r in rows]
hdr, body = cells[0], cells[2:]
esc = lambda s: s.replace('%', r'\%').replace('_', r'\_')
out = [r'\begin{table*}[t]\centering\footnotesize',
       r'\caption{Throughput change from 3 to 5 nodes per workload (negative = slower on 5 nodes)}',
       r'\label{tab:scaling}',
       r'\begin{tabular}{l' + 'r' * (len(hdr) - 1) + r'}\hline',
       ' & '.join(map(esc, hdr)) + r' \\ \hline']
out += [' & '.join(map(esc, r)) + r' \\' for r in body]
out += [r'\hline\end{tabular}\end{table*}']
pathlib.Path('paper/tables/scaling.tex').write_text('\n'.join(out) + '\n')
PY

# 3. Self-contained figures and appendix inputs (for Overleaf / standalone TeX builds).
cp "$A/fig_throughput.pdf" "$A/fig_latency_avg.pdf" "$P/figures/"
cp "$A/fig_latency_p99.pdf" "$A/raw_values.tex" "$P/appendix/inputs/"
cp results/raw/mongo_3n_workloada_rep1_run.log \
   results/raw/redis_3n_workloada_rep1_run.log \
   results/raw/cassandra_3n_workloada_rep1_run.log \
   "$P/appendix/inputs/"

# 4. Appendix: the 10 repetitions of a (db, nodes, workload, phase) run the SAME
#    command line, so keep one copy of each, with its header, in execution order.
awk '/^# / {hdr=$0; next} NF && !seen[$0]++ {print hdr; print $0; print ""}' \
  results/commands.txt > "$P/appendix/commands_dedup.txt"

echo "tables:    $(ls "$P/tables" | tr '\n' ' ')"
echo "figures:   $(ls "$P/figures" | tr '\n' ' ')"
echo "appendix:  $(ls "$P/appendix/inputs" | tr '\n' ' ')"
echo "commands:  $(grep -c '^docker' "$P/appendix/commands_dedup.txt") distinct command lines \
(of $(grep -c '^docker' results/commands.txt) in results/commands.txt)"
