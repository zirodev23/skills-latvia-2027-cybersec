# Task 1 — Security assessment report

Assessor: ______  Date: ______  Scope: ______

## Executive summary (max 500 words, for management — no commands)
- What was assessed and how (one sentence).
- Most important risk in plain words: who can see what, and what it would cost the company.
- Overall risk level.
- Top 3 recommendations, in priority order.

## Findings
| Nr. / ID | Vulnerability description | Severity 0–10 | Risk Low / Medium / High / Critical | Why is it a problem? | Recommendation |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |

Severity guide: 9–10 data readable by anyone on the network without a password · 7–8 readable by any valid user / password guessable · 4–6 needs extra conditions · 1–3 information leak only.

## Evidence (one block per finding)
### Finding 1
- Command(s), run as which user, from which host:
```
$ command
output (only the lines that prove it)
```
- What this proves:

## Before you submit: does your evidence really prove it?
- [ ] Reachability tested **from the client**, not only `ss` on the server
- [ ] Policy proven by a functional test, not only `Syntax OK` / `active`
- [ ] Access tested as the real user (`sudo -u …`), not as root
- [ ] HTTPS tested with `--cacert`, never `-k`
- [ ] SSH tested in a **new** session
- [ ] "Blocked" means 401/403 (or firewall-filtered), not a timeout/404/5xx caused by breakage
