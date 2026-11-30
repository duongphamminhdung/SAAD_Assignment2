# TP2 paper — Team November

LaTeX sources for the three submission files (assignment: `LOG8430E_F25_TP2_announcement.pdf`).

| File | Output | Content |
|---|---|---|
| `TP2_TeamNovember.tex` | `TP2_TeamNovember.pdf` | IEEE conference paper, ≤ 5 pages + bibliography |
| `appendix/TP2_TeamNovember_Appendix.tex` | `TP2_TeamNovember_Appendix.pdf` | exact YCSB commands · one complete run per DB · raw values |
| `zip -r TP2_TeamNovember_Configs.zip mongo redis cassandra workloads fix.sh analysis` | `TP2_TeamNovember_Configs.zip` | configuration archive (compose files, redis.conf, run scripts, workloads, analyze.py) |

`IEEEtran.cls` / `IEEEtran.bst` are in this folder (copied from the official IEEE conference
template). Rename to the final team name everywhere (`TeamNovember`) if it changes — TP1 used
"Team November".

## Build

```bash
cd paper
./build.sh                          # regenerate tables/ + appendix/commands_dedup.txt from results/analysis
latexmk -pdf TP2_TeamNovember.tex   # main paper
cd appendix && latexmk -pdf TP2_TeamNovember_Appendix.tex
```

`build.sh` only copies/converts files, it never compiles. Tables come from
`results/analysis/*.tex` (written by `analysis/analyze.py`) with `table` → `table*` so they span
both IEEE columns; never edit `paper/tables/` by hand.

## What is written vs. what the team must write

Per the course AI rules, **every prose section is a DRAFT generated with AI assistance** and the
team must rewrite it in its own words and be able to defend every sentence:

- Factual parts transcribed from the repo: Experimental Setup (Table II), Workloads (Table III),
  IoT scenario, Methodology, Results captions.
- Analysis drafted from the data and from the literature: Abstract, Introduction, Context
  (Table I), Literature Review, Hypotheses H1–H5, Discussion, Conclusion. Every number in the
  Discussion was computed from `results/analysis/throughput.md` / `latency.md`; the Literature
  Review only describes well-known papers — verify each one and read them before keeping.
- Red `[...]` = facts only the team can supply: machine specs, e-mails, submission date, and
  the MongoDB / Redis academic papers (still missing).

## Layout (verified 2026-11-30)

Main paper: **5 pages of body + references on page 6** (limit: 5 pages excluding bibliography).
Full-width floats on page 5: Fig. 1 (throughput), Table IV (throughput ± CI), Fig. 2 (average
latency), both figures at `0.75\textwidth`. To stay within the limit: the scaling table is
generated (`tables/scaling.tex`) but **not included** — its numbers are in the Discussion text;
the p99 latency figure and the per-rep raw values are in the Appendix. If you shorten the text,
you can re-add `\input{tables/scaling.tex}` in Results and/or `\input{tables/latency.tex}`.

Appendix: 13 pages — commands (60 distinct lines), one complete run per DB, raw values, p99
figure. Both documents compile with 0 undefined references and 0 overfull boxes.

## TODO before submitting

- [ ] Rewrite the draft sections in your own words (see above); then language editing only.
- [ ] Team name + author block: department, e-mails, submission date.
- [ ] Test machine specs (CPU, RAM, OS, Docker version) in Experimental Setup — owner of the
      machine fills them; also in the repo README.
- [ ] `references.bib`: verify every entry (title, venue, year, DOI); add ≥ 1 academic paper per
      database that you actually read (MongoDB and Redis are still missing; Cassandra has
      Lakshman & Malik). Keep only sources you cite in the text.
- [ ] Compile both PDFs, check the IEEE format, upload to Moodle (paper due Dec 5, 23:59).
