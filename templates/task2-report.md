# Task 2 — Hardening: short report (no executive summary)

| Change / test area | Expected | Actual | Evidence (command → key output line) |
|---|---|---|---|
| Web and file access | per access matrix | | |
| SSH | new key login works, password refused | | |
| Firewall | 22 and 9090 only from 10.54.0.20, 443 for all, rest blocked | | |

Collector export: `~/submission/B_config` (copied with scp at __:__).
Backups of original configs: ______

## Before you submit: does your evidence really prove it?
- [ ] Reachability tested **from the client**, not only `ss` on the server
- [ ] Policy proven by a functional test, not only `Syntax OK` / `active`
- [ ] Access tested as the real user (`sudo -u …`), not as root
- [ ] HTTPS tested with `--cacert`, never `-k`
- [ ] SSH tested in a **new** session
- [ ] "Blocked" means 401/403 (or firewall-filtered), not a timeout/404/5xx caused by breakage
