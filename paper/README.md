# TP2 paper — Team Avatar

The final report is [TP2_TeamAvatar.pdf](TP2_TeamAvatar.pdf). The other submission files are
[TP2_TeamAvatar_Appendix.pdf](appendix/TP2_TeamAvatar_Appendix.pdf) and
[TP2_TeamAvatar_Configs.zip](../TP2_TeamAvatar_Configs.zip).

Build the final PDFs from this directory:

```bash
latexmk -pdf TP2_TeamAvatar.tex
(cd appendix && latexmk -pdf TP2_TeamAvatar_Appendix.tex)
```

## Team November draft notes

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
- Red `[...]` = facts only the team can supply: machine specs, e-mails, submission date.

Review pass against the official rubric (2026-11-30, evening; no TA grading was available):
Abstract made precise ("best of the other two", 116 words); typo `1 6384` → `16 384` hash slots;
the Literature Review now says Abu Kausar ran standalone instances on one PC and the Pang
sentence is softened ("causes query latency spikes"); the Discussion no longer claims MongoDB
reads hit disk (the ~100 MB data set fits in WiredTiger's cache), the Limitations say the same,
the Redis scan ratio is corrected to 36–50×, and "Hypotheses Revisited" gained a paragraph that
links the MongoDB write results back to Ferreira 2024 (−58% throughput, +175% response time,
reads ≈ +9%) and Abu Kausar 2022 — both checked against the full texts. To pay for it, the
Chodorow/docs sentence and the Davoudian/Kleppmann sentence were removed from the Literature
Review (all four are still cited in Context/Introduction/Table I).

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

## TODO before submitting

- [ ] Rewrite the draft sections in your own words (see above); then language editing only.
- [ ] Team name + author block: department, e-mails, submission date.
- [ ] Test machine specs (CPU, RAM, OS, Docker version) in Experimental Setup — owner of the
      machine fills them; also in the repo README.
- [ ] `references.bib`: 19 entries, all cited; each database has ≥ 1 academic paper (MongoDB:
      Abu Kausar 2022, Ferreira 2024; Redis: Rabl 2012, Pang 2023; Cassandra: Lakshman & Malik,
      DeCandia 2007). Still read each one and re-check title/venue/year/DOI before submitting.
- [ ] If the TA grading asks for something not covered above, map it to the rubric items and
      edit the matching section; keep the body within 5 pages (see Layout).
- [ ] Compile both PDFs, check the IEEE format, upload to Moodle (paper due Dec 5, 23:59).
