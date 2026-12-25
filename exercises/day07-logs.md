# Day 07 — Logs: what already happened? (≈60 min)

**Competition link:** slide 07 `less …/skills-access.log`; competence "Investigation and Digital Forensics" (15%).

## Setup
`./labctl day 7` then `./labctl server`

## Learn
A combined log line:
```
203.0.113.66 - anna [04/Dec/2026:10:00:50 +0000] "GET /secure/ HTTP/1.1" 200 540 "-" "hydra"
  client IP    user     time                       request           code size       user-agent
```
```bash
sudo less /var/log/apache2/skills-access.log          # /text to search, n next, q quit
sudo awk '{print $1}' /var/log/apache2/skills-access.log | sort | uniq -c | sort -rn   # requests per IP
sudo awk '{print $9}'  /var/log/apache2/skills-access.log | sort | uniq -c            # status codes
sudo grep '203.0.113.66' /var/log/apache2/skills-access.log
sudo journalctl -u apache2 --since today --no-pager
sudo journalctl -u ssh --no-pager | tail
```
**Forensics rule:** never edit the original log. Copy evidence out: `sudo grep … > ~/evidence-web.txt`.

## Do
1. Which IP is not from the 10.54.0.0/24 network? What tools did it use (User-Agent)?
2. Write the attacker's timeline: minute by minute, what they requested and what they got (status code).
3. Did they get report.txt? Through which URL? Which config problem made that possible?
4. 25 × 401 then one 200 for `anna` — what attack is that? What does it say about anna's password?
5. Which internal user read salaries.csv but should not be allowed to? Which config line allowed it?
6. Save the relevant log lines to `~/evidence-web.txt` and reference them in your findings.

## Done when
A 6–8 line timeline with times, and each step linked to a finding number.
