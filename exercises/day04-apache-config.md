# Day 04 — Reading an Apache config like an auditor (≈60 min)

**Competition link:** slides 05–06 — `cat …/skills.conf`, `grep -n 'Alias'`.

## Setup
`./labctl day 4` then `./labctl server`

## Learn
```bash
cat /etc/apache2/sites-available/skills.conf
grep -n -E 'Alias|Directory|Location|Require|Auth|Options' /etc/apache2/sites-available/skills.conf
ls -l /etc/apache2/sites-enabled/       # only enabled sites matter
```
| Directive | Meaning |
|---|---|
| `DocumentRoot /x` | URL `/` = folder `/x` |
| `Alias /secure /y` | URL `/secure/…` = folder `/y/…` |
| `<Directory /y>` | rules for a **folder** (any URL that reaches it) |
| `<Location /secure>` | rules for a **URL** |
| `Require all granted` | anyone |
| `Require valid-user` | any user who has a password in AuthUserFile |
| `Require group webusers` | only users listed in that group in AuthGroupFile |
| `<Files "x">` | rules for a **file name**, wherever it is; overrides `<Directory>` |
| `Options Indexes` | shows a file listing when there is no index.html |

## Do
1. Draw a map: each URL prefix → folder → who may access.
2. How many URLs lead to `/srv/skills/private`? Which of them asks for a password?
3. `/secure` says "only webusers". Does the config really enforce that? Compare `Require` with the comment above it. Open `/etc/apache2/skills-groups`.
4. Unix account ≠ BasicAuth identity: Apache does **not** look at `/etc/passwd` or `getent group`. It only knows the users in `AuthUserFile` and the groups in `AuthGroupFile`. Is `outsider` a web user? Is `www-data` in the *web* group file?
5. Where is the password file (`AuthUserFile`)? Is that folder served to the public? Ubuntu blocks `.ht*` files by default (see `FilesMatch` in `/etc/apache2/apache2.conf`) — does skills.conf keep that protection?
6. Look up each directive you are unsure about: `man apache2` is thin — read the comments in `/etc/apache2/apache2.conf`.
7. Write findings #2, #3, #4 (one paragraph each, just like Day 03). Mark which ones are **independent root causes** of the report leak.

## Done when
You found at least 3 Apache problems and can say which two causes leak report.txt *independently* (fixing one does not fix the other).
