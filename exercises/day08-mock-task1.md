# Day 08 — MOCK TASK 1: security assessment (2 h, 30 points)

**Exactly like the competition: read and test only. Do NOT change anything.**

**Rules as in the competition:** no AI tools, at most 30 min internet, `man` is free.

## Setup
`./labctl day 8` — a new HR area was added since yesterday.

## Scope (what the "client" gives you)
- Server 10.54.0.10, your account `candidate` (sudo for reading).
- Question from the client: *"Who can read `/srv/hr/payroll/payroll-2026-12.csv`? Only HR (user ilze) should."*
- Accounts to test: ilze (HR), member, outsider. HTTP users in `/etc/apache2/hr.htpasswd` (test logins: `ilze:ilze`, `outsider:outsider`).
- Find **two independent root causes** — fixing one must not fix the other.

## Deliverable
On the client: `mkdir -p ~/submission && cp ~/templates/task1-report.md ~/submission/` and fill it in:
- Executive summary ≤ 500 words, for a manager (no commands there).
- Findings table: ID, description, severity 0–10, risk Low/Medium/High/Critical, why it is a problem, how to fix.
- Evidence appendix: exact commands + their output.

## Timebox
| min | |
|---|---|
| 0–15 | recon: id, getent, ip, ss, config files |
| 15–60 | file path test (namei, stat, test -r) and HTTP test (curl, from the client!) |
| 60–75 | logs |
| 75–120 | write the report — **leave 45 min for writing**, this is where points are |

## Self-check
After you finish, compare with `instructor/answers.md` → Day 08 (or ask your teacher).
