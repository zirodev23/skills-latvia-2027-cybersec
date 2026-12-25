# Skills Latvia 2027 — Kiberdrošība pusfināls: 21-day practice plan

One exercise per day, built from the semi-final presentation (Task 1 assessment 30 p, Task 2 hardening 50 p, Task 3 Root-Me HTTP 20 p).

## Environment: Docker on Ubuntu (no VPS, no WSL needed)
Four containers on a private network 10.54.0.0/24 — the same addresses as the competition slides:

| Host | IP | Role |
|---|---|---|
| server (`skills.test`) | 10.54.0.10 | "company system": Ubuntu 24.04 + systemd, Apache HTTPS, SSH, UFW, panel on 9090 |
| client | 10.54.0.20 | your (admin) workstation: curl, nmap, ssh, scp — positive tests |
| office | 10.54.0.21 | another office PC: `./labctl office` — negative tests (what must be blocked) |
| target (`target.test`) | 10.54.0.30 | vulnerable web app for Task 3; also at http://127.0.0.1:8080 for your browser |

Nothing is exposed beyond 127.0.0.1. The server runs privileged (needed for systemd and ufw) — its firewall only affects the container's own network.

```bash
./labctl up          # first time (~3 min build)
./labctl day 1       # reset to a clean state + prepare that day
./labctl server      # shell on the server as candidate (sudo)
./labctl client      # shell on the workstation
./labctl check 9     # automatic score on hardening days (9–15, 21)
./labctl flag 'FLAG{...}'
./labctl down
```
Every `day N` (and `drill`) resets the lab, so a broken config never carries over.
**It also deletes every file you made inside the containers.** Keep notes on your own computer, and copy a finished report out before the next `day N`:
```bash
docker cp skillslab-client-1:/home/candidate/submission ./submission-day08
```
Students: don't open `lab/target/` or `instructor/` — they contain the answers.

## Repetition (built into every day)
- **Days 02–08:** start with 10 minutes redoing yesterday's "Do" list from memory, without notes.
- **From Day 09 on:** start with one random drill, then the day's exercise:
  ```bash
  ./labctl drill     # resets the lab and plants 3 random weaknesses (permissions, a stray service, Apache or SSH)
  ./labctl server    # cat ~/DRILL.txt - answer in 15-20 min
  ./labctl answer    # compare
  ./labctl day 9     # then the normal exercise
  ```
  Every drill is different (paths, modes, ports, file names), so you repeat the *skill*, not the answer.
- **Each mock is done twice** (see calendar). Write down the score and time both times.

## Calendar to the semi-final (Thu 14 January 2027)
| Date | What |
|---|---|
| Sun 6 Dec | `./labctl up`, look around; optional Bandit 0–5 |
| Mon 7 – Sun 13 Dec | Days 01–07 |
| Mon 14 Dec | **Day 08 — mock Task 1 (2 h)** |
| Tue 15 – Sun 20 Dec | Days 09–14 |
| Mon 21 Dec | **Day 15 — mock Task 2 (2 h)** |
| Tue 22 – Sun 27 Dec | Light week: one `./labctl drill` a day (20 min); Wed 23 redo Day 08 mock without notes |
| Mon 28 – Thu 31 Dec | Days 16–19 |
| Fri 1 Jan | rest |
| Sat 2 Jan | **Day 20 — mock Task 3 (90 min)** |
| Sun 3 Jan | rest |
| Mon 4 Jan | **Day 21 — full rehearsal #1 (5.5 h)** |
| Tue 5 – Fri 8 Jan | drill each day + redo the mock where you scored lowest (Tue 08, Wed 15, Thu 20, Fri the weakest again) |
| Sat 9 Jan | **Day 21 — full rehearsal #2**, target +15 points |
| Sun 10 Jan | Day 15 mock again — target 45/50 in under 90 min |
| Mon 11 – Tue 12 Jan | two drills a day; review notes and report templates |
| Wed 13 Jan | rest, sleep |
| **Thu 14 Jan** | **Semi-final** |

## Plan
| Day | Topic | Competition part |
|---|---|---|
| 01 | Accounts, groups, IPs, listening ports | Task 1 |
| 02 | File permissions basics | Task 1/2 |
| 03 | Whole-path permissions: namei, test -r | Task 1 |
| 04 | Reading Apache config (Alias, Require, Auth) | Task 1 |
| 05 | curl, HTTPS, BasicAuth, status codes | Task 1 |
| 06 | nmap vs ss, the exposed panel | Task 1 |
| 07 | Log analysis and attack timeline | Task 1 (forensics) |
| **08** | **Mock Task 1 — 2 h, report** | Task 1 |
| 09 | Fixing permissions to an access matrix | Task 2 |
| 10 | Apache access control, configtest, reload | Task 2 |
| 11 | SSH keys | Task 2 |
| 12 | sshd hardening, effective config | Task 2 |
| 13 | UFW firewall | Task 2 |
| 14 | Validation, collector export, scp, short report | Task 2 |
| **15** | **Mock Task 2 — 2 h, auto-scored /50** | Task 2 |
| 16 | Source, robots, headers, POST, IP bypass | Task 3 |
| 17 | Cookies, IDOR | Task 3 |
| 18 | Directory traversal, backup files | Task 3 |
| 19 | SQL and command injection | Task 3 |
| **20** | **Mock Task 3 — 90 min + proof report** | Task 3 |
| **21** | **Full rehearsal 120/120/90** | all |

## Competition rules to practise from day 1
- **No AI tools** in the competition — students should solve the exercises without them too.
- **At most 30 minutes of internet browsing** — learn to live in `man` pages. Mock days (08, 15, 20, 21) enforce both.

## What a result does NOT prove (from the organiser's teacher material)
`ss` ≠ reachable from another machine · `Syntax OK` / `active` ≠ correct policy · root can read ≠ the user can read · `curl -k` bypasses TLS trust · an open SSH session ≠ a new login works · timeout/404/5xx ≠ access control · Unix account ≠ BasicAuth user. The checklist is at the bottom of each report template.

## Extra practice (needs internet/account, use before the competition)
- Before Day 01, or as homework: **OverTheWire Bandit** levels 0–15 (Linux basics over SSH).
- Alongside Days 16–20: **PortSwigger Web Security Academy** (access control, authentication, information disclosure) and **Root-Me Web-Server** challenges.
- Also suggested: TryHackMe, HTB Academy, VulnHub (offline VMs), DVWA / OWASP Juice Shop.

Full organiser material (Latvian) with a day-by-day mapping: `docs/teacher-reference-lv.md`.

Daily exercises: 45–90 min. Mock days take the full task time. Templates for all three reports are in `templates/` (also at `~/templates` on the client).
