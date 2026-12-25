# Day 18 — Files the server should not give you (≈60 min)

## Setup
`./labctl day 18`, browser at http://127.0.0.1:8080/

## Learn
- **Directory traversal:** `?file=welcome.txt` → the server opens `brochures/welcome.txt`. `../` means "one folder up".
  `curl "http://target.test:8080/l5/download?file=../secret_flag.txt"`. Sometimes encode it: `..%2f`.
  Note: curl normalises `../` in the *path*, use `--path-as-is` when the traversal is in the URL path itself.
- **Backup and editor files:** developers leave `login.php.bak`, `login.php~`, `.old`, `.swp`, `config.bak`, `.git/`.
  If the page mentions `login.php`, try the variants.
- **Weak / default passwords:** admin/admin, admin/password, company name + year.

## Do
- **L5** read `secret_flag.txt`.
- **L6** find the backup, log in, get the flag.
- Write a 3-line fix for each (allow-list of file names / never deploy backups / unique strong passwords + lockout).
