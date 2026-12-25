# Day 15 — MOCK TASK 2: hardening and validation (2 h, 50 points)

**Rules as in the competition:** no AI tools, at most 30 min internet, `man` is free.

## Setup
`./labctl day 15` — clean baseline, nothing fixed. Start a timer.

## The client's requirements
1. **Files:** access matrix from Day 09.
2. **Web:** requirements table from Day 10.
3. **SSH:** candidate logs in only with key `~/.ssh/id_ed25519_skills`; no passwords; no root; only candidate allowed.
4. **Firewall:** table from Day 13; the 9090 test service must keep running. Do positive tests from the client and negative tests from the office PC.
5. **Evidence:** collector export in `~/submission/B_config` on the client + `~/submission/task2-report.md` with Expected/Actual/Evidence.

## Strategy
| min | |
|---|---|
| 0–10 | read everything, back up configs (`mkdir -p ~/backup && sudo cp -a /etc/apache2 /etc/ssh ~/backup/`) |
| 10–30 | files + SSH key (key first — you need it for the rest) |
| 30–60 | Apache |
| 60–80 | sshd + ufw (old session open!) |
| 80–100 | validate everything from the client |
| 100–120 | export + report |

Partial points exist — never leave a requirement untouched; a partly working one scores.

## Score
`./labctl check 15` → x / 50. Write down the time each block really took.
