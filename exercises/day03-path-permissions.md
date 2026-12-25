# Day 03 — The whole path matters: namei and test (≈45 min)

**Competition link:** slide 06 — `namei`, `ls -ld`, `stat`, `sudo -u outsider test -r`.

## Setup
`./labctl day 3` then `./labctl server`

## Learn
To read `/a/b/c.txt` a user needs `x` on `/`, `/a`, `/a/b` **and** `r` on `c.txt`. One missing `x` anywhere blocks everything.
```bash
namei -l /srv/skills/private/report.txt     # every path component with owner/group/mode
sudo -u outsider test -r /srv/skills/private/report.txt
printf 'exit=%s\n' "$?"                      # 0 = yes, readable   1 = no
```
`test -r` is better evidence than `cat`: it does not print the secret into your report.

## Do
1. Run `namei -l` on report.txt. Circle the line(s) that let outsider in.
2. Build an **evidence table** for report.txt and salaries.csv × users member / outsider / www-data, using only `test -r` and exit codes.
3. Experiment in `/tmp/skills-demo`: make a directory `box` with mode 700 and a file inside with 644. Can outsider read the file? Why not, if the file is 644?
4. Opposite: directory 711, file 644. Can outsider `ls` the directory? Can outsider `cat box/file` if they know the name? (This is a classic hidden-but-readable bug.)
5. Write **finding #1** in one paragraph: what is wrong, which command proves it, which data is exposed. Don't fix anything — Task 1 is read-only.

## Done when
Your evidence table has exit codes for 6 combinations and finding #1 is written.
