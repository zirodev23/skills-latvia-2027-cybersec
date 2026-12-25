# Day 17 — Who am I? Cookies and IDOR (≈60 min)

## Setup
`./labctl day 17`, browser at http://127.0.0.1:8080/

## Learn
- The server remembers you with **cookies**. Anything the client stores, the client can change.
  DevTools → Storage/Application → Cookies (double-click to edit). curl: `-b 'name=value'`, save with `-c jar.txt`.
- `dXNlcg==` — trailing `=` often means **base64**: `echo dXNlcg== | base64 -d`, `printf admin | base64`.
- **IDOR** (Insecure Direct Object Reference): `?id=1003` is mine — what about `1002`, `1001`? The server must check *ownership*, not just "logged in".
```bash
for i in $(seq 1000 1010); do printf '%s ' $i; curl -s -o /dev/null -w '%{http_code}\n' "http://target.test:8080/l4/invoice?id=$i"; done
```

- **Compare sessions:** open one normal window and one private window (or two browser profiles). Log in differently in each and compare the same request in DevTools → Network: which header or cookie makes the difference?

## Do
- **L3** log in as guest/guest, become admin.
- **L4** read somebody else's invoice. Which one is the valuable one?
- For both: what should the developer have done instead? (server-side sessions; authorization check per object)
