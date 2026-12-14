# Execution package (Day 8)

*Fictional project. Durations, thresholds and owners are assumptions. The Olist baseline numbers are NOT filled in yet: the dataset was not available in the workspace.*

## 1. Success metrics and SLOs
**Business goal:** fewer "where is my order" contacts and better review scores on late orders. **North Star:** share of late orders where the customer was notified before the original promised date passed.

| SLO | Target | Why |
|---|---|---|
| Ingestion availability | 99.9% of valid carrier events accepted | Missed events mean missed delays |
| Event-to-notification latency | p95 under 5 minutes from event stored to message handed to provider | Early notice is the whole value |
| Duplicate notifications | Under 0.1% of notifications | Trust and annoyance |
| Provider hand-off success | 99% of messages accepted by provider (after retries) | Reliability |
| False alarms | Under 10% of notified orders arrive on time | Credibility of the message |

Error budget idea: 99.9% leaves about 43 minutes of failure per 30 days. If the budget is used up, stop launching and fix reliability first.

## 2. Rollback triggers (automatic pause, then a person decides)
- Duplicate notification rate above 0.5% over 15 minutes.
- p95 latency above 15 minutes for 30 minutes.
- Provider error rate above 5% for 15 minutes.
- Unsubscribe or complaint rate above twice the baseline.
- Support contacts per notified order more than 10% above the control group.
- Dead-letter queue depth growing for 30 minutes.
- Any confirmed legal or consent violation: stop immediately.

Rollback action: a feature flag turns notifications off. Events keep being stored so nothing is lost and sending can resume or be replayed.

## 3. Ramp
| Stage | Share of orders | Minimum duration | Move on only if |
|---|---|---|---|
| 1 | 1% | 3 days | No rollback trigger fired; duplicates under 0.1%; messages render correctly; legal sign-off done |
| 2 | 10% | 4 days | SLOs met; false alarms under 10%; support contacts not up |
| 3 | 50% | 5 days | Same, plus the control comparison shows no harm |
| 4 | 100% | Hold 7 days | Stable; hand over to operations; retro |

A holdout group (for example 5% of orders) stays without notifications so the effect on contacts and reviews can be measured.

## 4. Dependency map and critical path
![Dependencies](dependencies.png)

Computed by `scripts/critical_path.py` from `data/tasks.csv` (results in `data/schedule.csv`):
- **Total: 43 working days.**
- **Critical path: A event schema (3) then E notification service (7) then F provider integrations (6) then I integration and load test (6) then K 1% pilot (7) then L ramp (14).** Any delay on these delays launch day for day.
- Slack: webhook ingestion B has 5 days, idempotent store C 7, lateness rule D 8, observability H 7, consent G 2, legal review J 3.
- The ramp alone is 14 of the 43 days, so shortening it risks safety more than it saves time.
- External dependencies: carriers (event quality), email and SMS providers (sandbox access), Legal (consent review), Support (new macros and metrics).

## 5. Risk register (8 risks)
Score = likelihood x impact (each 1 to 5). Full table: `data/risks.csv`.

| ID | Risk | L | I | Score | Mitigation |
|---|---|---|---|---|---|
| R1 | Carrier events late, duplicated or out of order | 5 | 3 | 15 | Idempotent processing, ignore older ETA updates, replay from store |
| R2 | False alarms (notified, arrives on time) | 3 | 4 | 12 | Conservative v1 rule: ETA slips 24+ hours; tune on pilot |
| R3 | Duplicate notifications | 3 | 4 | 12 | Dedupe key order_id + eta_version; send-once ledger |
| R7 | Carrier data too poor for estimates | 3 | 4 | 12 | Start with rich-data carriers; no notification instead of a guess |
| R4 | Consent or opt-out violations | 2 | 5 | 10 | Consent check before every send; legal gates pilot |
| R5 | Provider outage or throttling | 3 | 3 | 9 | Retry with backoff; second email provider; queue |
| R8 | Critical-path schedule slip | 3 | 3 | 9 | Weekly critical-path review; email first if needed |
| R6 | Support contacts rise instead of fall | 2 | 4 | 8 | Self-serve tracking link, hold ramp if contacts up 10% |

## 6. Baseline (Olist query)
Query: `sql/olist_baseline.sql`; how to run: `sql/README.md`. It computes (a) the late-delivery rate (delivered after the estimated date), (b) average review score for late versus on-time orders, and (c) review score by how many days late.

| Measure | Result |
|---|---|
| Late-delivery rate | [FILL IN after running on Olist] |
| Avg review score, on time | [FILL IN] |
| Avg review score, late | [FILL IN] |
| Share of 1 or 2 star reviews, late vs on time | [FILL IN] |

Testing status: the SQL runs without errors on a small made-up fixture and its late-rate agrees with an independent pandas calculation there. That fixture is not Olist, so none of its numbers belong in this project.

How to read the result: a link between lateness and low reviews is a correlation. Late orders may differ in other ways (distance, product type, seller). The pilot with a holdout group is what tests whether notifying customers helps.
