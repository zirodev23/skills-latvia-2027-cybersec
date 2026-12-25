# Day 12 — Hardening sshd without locking yourself out (≈60 min)

**Competition link:** slide 11 `sudo /usr/sbin/sshd -t` and `-T`. WorldSkills 2024 A2 "SSH user policy".

## Setup
`./labctl day 12`. First redo Day 11 quickly (key for candidate). Keep **two** terminals open on the server.

## The trap
Ubuntu reads `/etc/ssh/sshd_config.d/*.conf` **first**, and for most options **the first value wins**. Editing only the bottom of `sshd_config` can do nothing. That is why you always check the **effective** config:
```bash
sudo /usr/sbin/sshd -t                         # syntax test, silent = OK
sudo /usr/sbin/sshd -T | grep -Ei 'passwordauth|permitroot|allowusers|kbdinteractive|pubkey'
grep -rn . /etc/ssh/sshd_config.d/
```

## Requirements
- Only key login (`PasswordAuthentication no`, `KbdInteractiveAuthentication no`).
- No root login (`PermitRootLogin no`).
- Only `candidate` may log in via SSH (`AllowUsers candidate`).

## Do
1. Back up the config files.
2. Make the changes (where? decide after reading the trap above).
3. `sshd -t` → `sudo systemctl restart ssh`.
4. **Keep the old session open.** In a NEW client terminal, test the key login. Only if it works, close the old one. This is the habit judges look for.
5. Prove password login is refused: `ssh -o PubkeyAuthentication=no member@10.54.0.10` → `Permission denied (publickey)`. Note what the bracket lists.
6. Look at `sshd -T -C user=outsider,host=x,addr=10.54.0.20 | grep allowusers` — what does `-C` do?

## Check
`./labctl check 12` — aim for 13/13.
