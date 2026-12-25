# Day 02 — File permissions: read the 9 letters (≈45 min)

**Competition link:** Task 1 "failu piekļuve" and Task 2 "permissions".

## Setup
`./labctl day 2` then `./labctl server`

## Learn
`-rw-r-----  1 root webusers  report.txt`
- first letter: `-` file, `d` directory
- then 3×3: **owner** `rw-`, **group** `r--`, **others** `---`
- octal: r=4 w=2 x=1 → `rw-r-----` = **640**

On a **directory**: `r` = may list names, `x` = may enter / pass through, `w` = may create/delete files inside.

```bash
ls -l /srv/skills/private
ls -ld /srv/skills/private          # -d = the directory itself, not its contents
stat -c '%U %G %a %n' /srv/skills/private/*
```

## Do (practice in a scratch folder first)
```bash
mkdir -p /tmp/skills-demo && printf 'demo\n' > /tmp/skills-demo/note.txt
chmod 600 /tmp/skills-demo/note.txt;  ls -l /tmp/skills-demo
chmod u=rw,g=r,o= /tmp/skills-demo/note.txt; stat -c '%a' /tmp/skills-demo/note.txt
```
1. Convert without a computer: `rwxr-x---`, `rw-rw-r--`, `rwx--x--x`. Then: 750, 644, 600, 711.
2. Set note.txt so only you can read and write. Prove it with `sudo -u outsider cat /tmp/skills-demo/note.txt`.
3. Now look at `/srv/skills/private` and its two files. For each of member, outsider, www-data: can they read report.txt? salaries.csv? **Predict first, write it down.**
4. Check your prediction: `sudo -u outsider cat /srv/skills/private/report.txt`.

## Done when
You can explain in one sentence why outsider can read report.txt but not salaries.csv.
