# Day 16 — Black-box HTTP: look at everything (≈60 min)

**Competition link:** Task 3 Root-Me Red Team — browser, DevTools, `curl -i`. No SSH, no config files: only HTTP.

## Setup
`./labctl day 16`. Open **http://127.0.0.1:8080/** in your browser (host). From the lab client it is `http://target.test:8080/`.
**Do not open `lab/target/`** — that is the answer key.
Check flags with `./labctl flag 'FLAG{...}'`.

## Learn
- **View source** (Ctrl+U): comments, hidden fields, links.
- **DevTools → Network** (F12): every request, its headers, cookies, status code. "Edit and Resend" in Firefox.
- `/robots.txt`: tells search engines what *not* to index → tells you what is interesting.
```bash
read -r -p 'URL: ' ROOTME_URL       # like the competition slide
curl -i "$ROOTME_URL"
curl -i -A 'SkillsBrowser' http://target.test:8080/l2/agent         # change User-Agent
curl -i -d 'score=100' http://target.test:8080/l2/vote               # send POST data
curl -i -H 'X-Forwarded-For: 192.168.1.10' http://target.test:8080/l2/admin   # add a header
```

## Do
- **L1** Source & robots (flag comes in two halves).
- **L2** three flags: User-Agent, POST tampering (the dropdown is only a suggestion — the server decides), IP restriction.

For every flag, write in your notes: **observation → cause → proof request → impact → fix**. That is the Task 3 report format (Day 20).
