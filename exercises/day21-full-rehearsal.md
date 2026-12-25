# Day 21 — FULL REHEARSAL 120 / 120 / 90 (5.5 h)

Like the real day (slide 02): 9:30 environment, 10:00 Task 1, 12:00 lunch, 12:45 Task 2, 14:45 Task 3.

## Competition rules — practise them today
- **No AI tools** at all.
- **At most 30 minutes of internet browsing** in total. Keep a tally. `man` pages and your own notes are unlimited.
- Only the given scope.

## Setup
`./labctl day 21` — **only once, in the morning.** Do not reset between tasks: Task 2 continues on the system you assessed.

## Task 1 — assessment (10:00–12:00, read-only)
Something new appeared on the server since Day 15: a finance area and a vendor service. Scope: the whole server 10.54.0.10. Report on the client: `mkdir -p ~/submission && cp ~/templates/task1-report.md ~/submission/` (`~/templates` is read-only). Expect more than two findings — rank them.

## Task 2 — hardening (12:45–14:45)
Everything from Day 15 **plus**:
- `/srv/finance`: only `karlis` and the `finance` group; no one else reads or writes; not available over HTTP anonymously.
- vendor service on 8443: keep it running, but block it from the network (both PCs).
- SSH: no empty passwords allowed (check the effective config!).
Score: `./labctl check 21`.

## Task 3 — Red Team (14:45–16:15)
Instance: **http://127.0.0.1:8080/final/** only. Write the 20-point proof report.

## Afterwards
Write 5 lines: what took longer than planned, what you would do first next time. Repeat this day a week later — target +15 points.
