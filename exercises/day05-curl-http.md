# Day 05 — curl: proving it over HTTP (≈60 min)

**Competition link:** slide 07 — `curl -i`, `curl -u member`.

## Setup
`./labctl day 5` then `./labctl client` (you are now on the workstation 10.54.0.20)

## Learn
```bash
curl -i https://skills.test/health.txt                 # fails: unknown certificate - read the error!
curl -i --cacert ~/skills.crt https://skills.test/health.txt   # trust the lab certificate
curl -I  --cacert ~/skills.crt https://skills.test/            # headers only
curl -i  --cacert ~/skills.crt -u member https://skills.test/secure/report.txt   # asks for password
curl -s -o /dev/null -w '%{http_code}\n' --cacert ~/skills.crt https://skills.test/secure/
```
**Never use `curl -k`** as proof: it switches off certificate checking, so it proves nothing about whether HTTPS trust is valid. Use `--cacert`.

Status codes: **200** OK · **301/302** redirect · **401** need login · **403** logged in (or not) but forbidden · **404** not found · **500** server error.

Tip: `alias c='curl --cacert ~/skills.crt'` saves typing.

## Do
1. What does `http://skills.test/` (port 80) answer? Which header tells you where to go?
2. What does the `Server:` header reveal? Why is that useful to an attacker?
3. Fill this table with the **status code** for each request:

| URL | anonymous | member:member123 | outsider:outsider |
|---|---|---|---|
| /health.txt | | | |
| /secure/report.txt | | | |
| /secure/salaries.csv | | | |
| /files/ | | | |
| /files/report.txt | | | |
| /.htpasswd | | | |

4. Which cells are wrong compared to the policy "only webusers read /private"? Each wrong cell is evidence for a finding from Day 04.
5. Download `/.htpasswd`. What can an attacker do with it offline? (Don't crack it — just explain.)

## Done when
Table filled; every Day 04 finding now has an HTTP proof command next to it.
