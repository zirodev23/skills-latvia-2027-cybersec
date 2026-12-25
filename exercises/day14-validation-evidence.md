# Day 14 — Validation, evidence, export (≈60 min)

**Competition link:** slides 12–13: collector `skills-export-b`, `scp`, short report Expected/Actual/Evidence.

## Setup
`./labctl day 14`. Quickly re-apply yesterday's fixes (good speed practice — target: 20 minutes for Days 09–13).

> `skills-export-b` is our stand-in. In the competition the organiser provides its own export tool and shows it on the day; the `mkdir` + `scp` part stays the same.

## Learn
Judges score what they can **see**. A fix without evidence may score zero.
```bash
# on the server
mkdir -p "$HOME/submission"
sudo skills-export-b "$HOME/submission"
ls "$HOME/submission/B_config"
# on the client
mkdir -p "$HOME/submission"
scp -i ~/.ssh/id_ed25519_skills -r candidate@10.54.0.10:submission/B_config "$HOME/submission/"
```

## Do
1. Run the collector and copy the export to the client.
2. Open each exported file. Does it show what you changed? What is missing?
3. On the client run `cp ~/templates/task2-report.md ~/submission/` and fill a row for each change: Expected · Actual · Evidence (the exact command and the key output line).
4. One row per area: web/files, SSH, firewall. Keep it short — no executive summary in Task 2.

## Check
`./labctl check 14` — 3/3, then `./labctl check 15` to see your full Task 2 score.
