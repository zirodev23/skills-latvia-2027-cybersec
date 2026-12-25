# Day 09 — Fixing permissions safely (≈60 min)

**Competition link:** Task 2 (50 points) begins here. Slide 10: `cp`, `chmod`, `chown`, `sudo -u`.

## Setup
`./labctl day 9` then `./labctl server`

## Golden rules of hardening
1. **Backup before change:** `sudo cp -a file file.bak` (or into `~/backup/`).
2. **One change → one test.** Never change five things and then test.
3. **Prove both sides:** the bad user is blocked **and** the good users still work.

## Access matrix (the requirement)
| Who | /srv/skills/private (dir) | report.txt | salaries.csv |
|---|---|---|---|
| root (owner) | full | read/write | read/write |
| webusers group (member, anna, www-data) | enter + list | read | read |
| everyone else (outsider) | nothing | nothing | nothing |

## Do
1. Write the target mode for the directory and both files in octal **before** typing any command.
2. Back up current modes: `stat -c '%a %U %G %n' /srv/skills/private /srv/skills/private/* > ~/perm-before.txt`
3. Apply with `sudo chmod` (and `sudo chown` if owner/group is wrong).
4. Test the whole matrix with `sudo -u <user> test -r …; echo $?` and `sudo -u outsider ls /srv/skills/private`.
5. Did HTTPS for member break? From the client: `curl --cacert ~/skills.crt -u member:member123 -s -o /dev/null -w '%{http_code}\n' https://skills.test/secure/report.txt` → must still be 200. Why does it still work? (hint: `id www-data`)

## Check
`./labctl check 9` (on the host, not inside the lab) — aim for 8/8.
