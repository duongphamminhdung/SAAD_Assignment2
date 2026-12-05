# SAAD_Assignment2 — LOG8430E TP2

Performance comparison of three NoSQL databases with YCSB: **MongoDB vs Redis vs Apache Cassandra**,
each deployed as a replicated cluster of 3 containers and 5 containers.

## Deadlines & deliverables (Moodle)

| Item | Due | File |
|------|-----|------|
| Presentation slides | Nov 30, 23:59 | `TP2_[TeamName]_ppt.pdf` |
| Research paper (IEEE format) | Dec 5, 23:59 | `TP2_[TeamName].pdf` |
| Appendix (exact commands, 1 successful full run per DB, raw values table) | with paper | `TP2_[TeamName]_Appendix.pdf` |
| Config archive (these folders) | with paper | `TP2_[TeamName]_Configs` |

Presentations: Nov 24 and Dec 1, 10 min + 2 min Q&A, at least 2 presenters, each team asks 2 questions.
Team name: **Team Avatar**.

## Repository layout

```
mongo/       replica set + run script            (3n + 5n, A–E + custom — recorded)
redis/       1 master + N replicas               (3n + 5n, A–E + custom — recorded)
cassandra/   masterless ring                     (3n + 5n, A–E + custom — recorded)
workloads/   custom workload (IoT telemetry) + the 3 candidates
results/     CSVs, raw YCSB logs, commands.txt   (appendix evidence)
results/analysis/  tables (md/tex), figures (pdf/png), checks.txt, raw values
analysis/    analyze.py: mean + 95% CI tables, figures, raw-values appendix table
paper/       LaTeX sources: IEEE paper + appendix document + build.sh (see paper/README.md)
```

## Shared experiment protocol — identical for all three databases

Any parameter change must be applied to **all** databases and both configurations, and re-runs redone.

- **Machine:** all recorded runs come from ONE machine (spec below) — never mix machines.
- **One cluster at a time:** `docker compose down` the other databases' stacks before benchmarking.
- YCSB 0.17.0, executed from an `eclipse-temurin:11-jre` container on docker network `tp2-net`.
- **Resource limits (team decision): every DB container capped at 2 CPUs / 2 GB RAM**
  (`deploy.resources.limits` in every compose file) — must be identical across all 3 databases.
- Parameters: `recordcount=100000`, `operationcount=100000`, `threads=16`.
- Workloads: core A–E **plus one custom workload** — team chose **IoT sensor telemetry** (`workloads/workload_custom`: 93% insert / 6% read / 1% scan, `latest` distribution).
- 10 repetitions per (database × node-config × workload); each rep = **wipe → load → run**.
- CSV schema: `db,nodes,workload,rep,section,metric,value`.

## Test machine (source of all results)

All 360 recorded reps were run on ONE machine on 2026-11-27/28, sequentially:
Redis → Mongo → Cassandra, one cluster at a time. The machine is a Windows 11 Home laptop
with an Intel Core Ultra 7 155H (16 cores / 22 threads), 32 GB RAM, and Ubuntu on WSL2
(15 GB) running Docker Desktop 4.36.0 / Engine 27.3.1 — same setup as stated in the paper's
Experimental Setup. The earlier results from the Mac (2026-11-18, colima) were **fully re-run**
and are superseded.

## Status board

- [x] Choose team name — **Team Avatar**
- [x] Define custom workload scenario — **IoT telemetry** chosen from the 3 candidates (`workloads/README.md`)
- [x] Redis: recorded runs A–E + custom on 3 & 5 nodes (10 reps each)
- [x] Mongo: recorded runs A–E + custom on 3 & 5 nodes (10 reps each)
- [x] Cassandra: recorded runs A–E + custom on 3 & 5 nodes (10 reps each) — 2 reps of 5n custom have
      1 failed INSERT each out of ~93k ops (QUORUM write timeout), tolerated via `MAX_FAILED_OPS`
      and reported in `results/analysis/checks.txt`; see `fix.sh`
- [x] Stats (mean, 95% CI) + tables + plots: `results/analysis/` (regenerated and verified 2026-11-30)
- [x] IEEE paper — `paper/TP2_TeamAvatar.tex` (5-page body + references on p. 6)
- [x] Slides — presented Dec 1
