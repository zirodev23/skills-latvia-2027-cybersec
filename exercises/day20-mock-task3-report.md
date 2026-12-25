# Day 20 — MOCK TASK 3: Red Team + proof report (90 min, 20 points)

**Rules as in the competition:** no AI tools, at most 30 min internet, `man` is free.

## Setup
`./labctl day 20`. Your assigned instance: **http://127.0.0.1:8080/mock/** (only this path and the site's `/robots.txt` are in scope). From the lab client: `http://target.test:8080/mock/`.

## Mission
The client *Northwind Logistics* asks: "Can an outsider read customer contracts on our portal?" Find a repeatable chain from zero knowledge to the proof (a flag).
Hints only if stuck >30 min: (1) robots (2) backups (3) the order number.

## Report — on the client: `mkdir -p ~/submission && cp ~/templates/task3-report.md ~/submission/`
| Part | Points | What to show |
|---|---|---|
| Observations | 3 | request/response facts (status codes, headers, what you saw) |
| Cause | 7 | **repeatable** HTTP steps — someone else can copy-paste your curl commands and get the same result |
| Result | 4 | the proof (flag) |
| Evidence | 4 | each claim linked to a request/response excerpt |
| Conclusion | 2 | impact + remediation for each weakness in the chain |

Tip: after you find the flag, **redo the chain from scratch using only your written curl commands**. If it doesn't work, the cause section loses points.

Timebox: 50 min hacking, 40 min writing.
