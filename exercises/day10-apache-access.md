# Day 10 — Apache access control: fix, test, reload (≈90 min)

**Competition link:** Task 2 "Web un faili — access policy"; slide 12 `apache2ctl configtest`.

## Setup
`./labctl day 10` then `./labctl server`

## Safe edit loop (memorise this)
```bash
sudo cp /etc/apache2/sites-available/skills.conf ~/skills.conf.bak
sudo nano /etc/apache2/sites-available/skills.conf
sudo apache2ctl configtest            # must say "Syntax OK"
sudo systemctl reload apache2         # reload, not restart: no downtime
systemctl status apache2 --no-pager
sudo journalctl -u apache2 --since '5 min ago' --no-pager   # if it failed
```
`Syntax OK` and `active` only mean Apache starts. They do **not** prove the access policy is right — only the curl tests below do.
A **timeout, 404 or 5xx is not access control.** "Protected" means the server answers 401 or 403 for the wrong user and 200 for the right one. If the right user also gets 500, you broke it, you did not secure it.

If you break it: `sudo cp ~/skills.conf.bak /etc/apache2/sites-available/skills.conf` and reload.

## Requirements
| URL | anonymous | outsider (has a password) | member / anna |
|---|---|---|---|
| /health.txt | 200 | 200 | 200 |
| /secure/report.txt | 401 | 401 or 403 | 200 |
| /files/… | 403 or 404 (share removed) | same | same |
| /.htpasswd | 403 or 404 | same | same |
| folders without index.html | no "Index of" listing | same | same |

Test login for anna: `-u 'anna:Summer2026!'` (single quotes, because of the `!`).

## Do (one requirement at a time, test after each)
1. `/secure`: replace `Require valid-user` with the group rule. Test outsider and member.
2. `/files`: the "temporary" share must go. Remove the Alias. Is the `<Directory /srv/skills/private>` block still needed for `/secure` to work? Try and see.
3. Move `.htpasswd` out of the web root to `/etc/apache2/skills.htpasswd` (`sudo mv`), give it `root:www-data 640`, update `AuthUserFile`. Then delete the "temporary" `<Files ".htpasswd">` block: it switches off Apache's default protection of `.ht*` files.
4. Remove `Indexes` from the public directory options (`Options -Indexes`). You cannot see this one on `/`, because index.html hides the listing.
5. Bonus: hide the version — `ServerTokens Prod`, `ServerSignature Off` in `/etc/apache2/conf-available/security.conf`.

## Check
`./labctl check 10` — aim for 15/15. Then rerun your Day 05 curl table: all "wrong" cells should now be fixed.
