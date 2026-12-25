# Day 01 — Lab tour: who, what, where (≈45 min)

**Competition link:** Task 1 starts with exactly these commands (slide 05).

## Setup
```bash
./labctl up        # first time only, ~3 min
./labctl day 1
./labctl server    # you are now "candidate" on the company server 10.54.0.10
```

## Learn
| Command | Answers the question |
|---|---|
| `id` / `id member` | Which UID and groups does a user have? |
| `getent passwd member` | Home dir and shell of an account |
| `getent group webusers` | Who is in a group? |
| `ip -br addr` | Which IP addresses does this machine have? |
| `sudo ss -lntp` | Which TCP ports are listening, and which program owns each? |

`-l` listening, `-n` numeric, `-t` TCP, `-p` process. `0.0.0.0:9090` means "every network card", `127.0.0.1:9090` means "only from this machine".

## Do
1. Run `id` for yourself, `member`, `outsider`, `anna`, `www-data`. Write a table: user → groups.
2. Who is in `webusers`? Is anyone there who you would not expect? (Think: what is `www-data`?)
3. List all human accounts: `getent passwd | awk -F: '$3>=1000'`.
4. Which IP does the server have? Which network is it in?
5. `sudo ss -lntp` — for every listening port write: port, program, bound to all or localhost.
6. Unix account ≠ web identity: `member` exists both as a Linux account (`id member`) and as a web BasicAuth user (in an htpasswd file, Day 04). They are **separate** lists with separate passwords; on Day 04 you will compare them.
7. Which of these ports would you expect on a web server? Which one is suspicious?

## Done when
Your notes have a user/group table and a port table with a "suspicious?" column. Keep this file on your own computer (the next `labctl day` wipes the containers) — Day 08 reuses it.
