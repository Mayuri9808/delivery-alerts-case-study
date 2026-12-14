# Delivery-delay notifications: TPM execution case study (Project 3)

A technical program management case study for a fictional marketplace (Marketly): proactively notify customers when a shipment will be late. Everything is a design exercise. Durations, thresholds and owners are assumptions. The Olist baseline numbers are not filled in until you run the query on the real dataset.

| File | What it is |
|---|---|
| `docs/ARCHITECTURE.md`, `docs/architecture.png` | Architecture, event flow, event schema, concepts |
| `docs/EXECUTION_PACKAGE.md` | SLOs, rollback triggers, 1/10/50/100% ramp, dependency map, critical path, risk register, baseline |
| `docs/dependencies.png` | Dependency map |
| `api/postman_collection.json`, `api/sample_event.json` | Postman request and sample event |
| `sql/olist_baseline.sql`, `sql/README.md` | Late-delivery baseline query and how to run it |
| `data/tasks.csv`, `data/schedule.csv`, `data/risks.csv` | Task list, computed schedule and critical path, risk register |
| `scripts/critical_path.py` | Computes the critical path |

Key results: 12 tasks, 43 working days, critical path A, E, F, I, K, L. 8 risks scored. SLOs and rollback triggers defined.

Limits: no real traffic, no real carrier data; the baseline needs the Olist dataset (Kaggle, not included here).
