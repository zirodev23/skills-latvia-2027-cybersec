# Day 06 — What can the network see? nmap vs ss (≈45 min)

**Competition link:** slide 07 — `nmap -sT -p 22,443,9090 10.54.0.10`.

## Setup
`./labctl day 6`, one terminal `./labctl client`, another `./labctl server`

## Learn
- `ss` (on the server) = what is **listening**.
- `nmap` (from the client) = what is **reachable**. A firewall makes the two differ.
```bash
nmap -sT -p 22,80,443,9090 10.54.0.10      # -sT full TCP connect, no root needed
nmap -sT -p- --min-rate 2000 10.54.0.10    # all 65535 ports
nmap -sT -sV -p 9090 10.54.0.10            # try to guess the service
```
**Rule:** a port in `ss` only proves something is listening. Reachability is proven only from another machine (the client).

States: **open** · **closed** (nothing listening, no firewall) · **filtered** (firewall dropped it).

**Ethics:** scan only the target you are given. In the competition: 10.54.0.10 only.

## Do
1. Scan all ports from the client. Compare with your `ss -lntp` table from Day 01.
2. Port 9090: what is it? `curl -s http://10.54.0.10:9090/`. Look around — what file should never be there?
3. On the server: `systemctl status panel --no-pager` and `systemctl cat panel`. Who started it, what does it serve, which address does it bind to?
4. Is there any firewall? `sudo ufw status verbose`.
5. Note: in the competition 9090 is the organiser's test service. Your finding is that **anyone** can reach it. The fix is a firewall rule, not stopping it.
6. Write the finding for 9090 (what, proof from client, proof from server, impact).

## Done when
Port table has three columns: listening (ss), reachable (nmap), should be reachable (your opinion with a reason).
