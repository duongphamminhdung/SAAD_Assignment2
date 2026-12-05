# TP2 paper — Team Avatar

The final report is [TP2_TeamAvatar.pdf](TP2_TeamAvatar.pdf). The other submission files are
[TP2_TeamAvatar_Appendix.pdf](appendix/TP2_TeamAvatar_Appendix.pdf) and
[TP2_TeamAvatar_Configs.zip](../TP2_TeamAvatar_Configs.zip).

| File | Output | Content |
|---|---|---|
| `TP2_TeamAvatar.tex` | `TP2_TeamAvatar.pdf` | IEEE conference paper, ≤ 5 pages + bibliography |
| `appendix/TP2_TeamAvatar_Appendix.tex` | `TP2_TeamAvatar_Appendix.pdf` | exact YCSB commands · one complete run per DB · raw values |
| `zip -r TP2_TeamAvatar_Configs.zip mongo redis cassandra workloads fix.sh analysis` (from the repo root) | `TP2_TeamAvatar_Configs.zip` | configuration archive (compose files, redis.conf, run scripts, workloads, analyze.py) |

`IEEEtran.cls` / `IEEEtran.bst` are in this folder (copied from the official IEEE conference
template). The first draft under the team's temporary TP1 name (`TP2_TeamNovember*`) was
removed from the repository; only the Team Avatar files above are current.

## Build

```bash
cd paper
./build.sh                          # regenerate tables/ + appendix/commands_dedup.txt from results/analysis
latexmk -pdf TP2_TeamAvatar.tex     # main paper
cd appendix && latexmk -pdf TP2_TeamAvatar_Appendix.tex
```

`build.sh` only copies/converts files, it never compiles. Tables come from
`results/analysis/*.tex` (written by `analysis/analyze.py`) with `table` → `table*` so they span
both IEEE columns; never edit `paper/tables/` by hand.

## Layout (verified 2026-11-30)

Main paper: **5 pages of body + references on page 6** (limit: 5 pages excluding bibliography).
Full-width floats on page 5: Fig. 1 (throughput), Table IV (throughput ± CI), Fig. 2 (average
latency), both figures at `0.70\textwidth`; the body ends on page 5 with about one line of
slack in each column. To stay within the limit: the scaling table is
generated (`tables/scaling.tex`) but **not included** — its numbers are in the Discussion text;
the p99 latency figure and the per-rep raw values are in the Appendix. If you shorten the text,
you can re-add `\input{tables/scaling.tex}` in Results and/or `\input{tables/latency.tex}`.

Appendix: 13 pages — commands (60 distinct lines), one complete run per DB, raw values, p99
figure. Both documents compile with 0 undefined references and 0 overfull boxes.
