# Day 11 — SSH keys (≈45 min)

**Competition link:** slide 11 `ssh -i ~/.ssh/id_ed25519_skills candidate@10.54.0.10`.

## Setup
`./labctl day 11` then `./labctl client`

## Learn
A key pair = **private key** (stays on the client, never copy it anywhere) + **public key** (goes into `~/.ssh/authorized_keys` on the server).
```bash
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_skills -C "candidate@skills"   # lab: empty passphrase, or `labctl check` cannot log in
ls -l ~/.ssh/
cat ~/.ssh/id_ed25519_skills.pub
```

## Do
1. Generate the key (name exactly `id_ed25519_skills`).
2. First connection: ssh shows the server's **host key fingerprint**. Do not just type yes — compare it with the server's own value: on the server run `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`. Never use `-o StrictHostKeyChecking=no` and never delete `known_hosts` lines to make a warning go away — in the competition a host-key warning is a finding, not an obstacle.
3. Install the public key on the server. The easy way: `ssh-copy-id -i ~/.ssh/id_ed25519_skills.pub candidate@10.54.0.10` (password: `candidate`).
4. Do it the manual way too (competition machines may lack ssh-copy-id): on the server create `~/.ssh` with mode 700 and `authorized_keys` with mode 600, owned by candidate. Explain why sshd refuses a key if `authorized_keys` is writable by others (`man sshd` → search `StrictModes`).
5. Test: `ssh -i ~/.ssh/id_ed25519_skills candidate@10.54.0.10 'id; hostname'` — no password prompt. Test in a **new** terminal: an already-open session proves nothing about new logins.
6. Debug skill: break it on purpose (`chmod 666 ~/.ssh/authorized_keys` on the server), connect with `ssh -v …`, read the server log `sudo journalctl -u ssh -n 20`, then fix it.

## Check
`./labctl check 11` — aim for 10/10.
