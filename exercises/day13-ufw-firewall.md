# Day 13 — UFW firewall: allow only what is needed (≈60 min)

**Competition link:** Task 2 "Ugunsmūris — vajadzīgie savienojumi"; slide 12 `ufw status verbose`.

## Setup
`./labctl day 13`; redo the Day 11 key quickly. Terminals: server, client (admin PC 10.54.0.20) and `./labctl office` (office PC 10.54.0.21).

## Requirements
| Port | Allowed from |
|---|---|
| 22/tcp SSH | only the admin workstation 10.54.0.20 |
| 9090/tcp test service | only the admin workstation 10.54.0.20 |
| 443/tcp HTTPS | anyone |
| everything else | blocked (80 included: HTTPS only) |

**Do not stop or disable the service on 9090.** In the competition it is the organiser's test service. The task description says a blocked or stopped service is not access control, and a stopped test proves nothing about the firewall. The service keeps running; the firewall decides who reaches it.

## Learn
```bash
sudo ufw status verbose
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from 10.54.0.20 to any port 22 proto tcp     # add SSH BEFORE enabling!
sudo ufw allow from 10.54.0.20 to any port 9090 proto tcp
sudo ufw allow 443/tcp          # the simple form 'ufw allow 22/tcp' allows SSH from anywhere
sudo ufw enable
sudo ufw status numbered      # delete a wrong rule: sudo ufw delete <n>
```

## Do
1. Before: nmap from the client and from the office PC (save to `~/nmap-before.txt`).
2. Add rules, **SSH rule first**, then enable.
3. **Positive tests** from the admin PC: 22, 443 and 9090 open; `curl -s http://10.54.0.10:9090/` still answers.
4. **Negative tests** from the office PC: 22, 80 and 9090 filtered; 443 open.
5. On the server: `ss -lntp` still shows 9090 listening and `systemctl status panel` is active. Both halves together are your evidence: the service works, and only the right machine reaches it.
6. Validation: member still gets report.txt over HTTPS; your key SSH still works.
7. Think: why is "I stopped the service" weaker evidence than "the service runs, admin PC reaches it, office PC is blocked"? Write one sentence for the report.

## Check
`./labctl check 13` — aim for 13/13.
