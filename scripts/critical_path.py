"""Compute earliest start/finish, slack and the critical path for the project plan (durations in working days)."""
import csv, os
base = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
tasks = {}
with open(os.path.join(base, "data", "tasks.csv")) as f:
    for r in csv.DictReader(f):
        tasks[r["id"]] = {"name": r["name"], "dur": int(r["days"]), "deps": [d for d in r["depends_on"].split("|") if d], "owner": r["owner"]}
es, ef = {}, {}
def fwd(t):
    if t in ef: return ef[t]
    es[t] = max([fwd(d) for d in tasks[t]["deps"]] or [0])
    ef[t] = es[t] + tasks[t]["dur"]
    return ef[t]
for t in tasks: fwd(t)
end = max(ef.values())
succ = {t: [u for u in tasks if t in tasks[u]["deps"]] for t in tasks}
ls, lf = {}, {}
def bwd(t):
    if t in lf: return ls[t]
    lf[t] = min([bwd(s) for s in succ[t]] or [end])
    ls[t] = lf[t] - tasks[t]["dur"]
    return ls[t]
for t in tasks: bwd(t)
rows = []
for t in tasks:
    slack = ls[t] - es[t]
    rows.append((t, tasks[t]["name"], tasks[t]["dur"], es[t], ef[t], slack, "YES" if slack == 0 else ""))
rows.sort(key=lambda r: (r[3], r[0]))
with open(os.path.join(base, "data", "schedule.csv"), "w", newline="") as f:
    w = csv.writer(f); w.writerow(["id", "task", "days", "earliest_start_day", "earliest_finish_day", "slack_days", "critical"]); w.writerows(rows)
print("Total duration (working days):", end)
print("Critical path:", " -> ".join(r[0] for r in rows if r[6]))
for r in rows: print(r)
