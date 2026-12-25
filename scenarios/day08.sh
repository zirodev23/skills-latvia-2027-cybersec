# Mock Task 1: a new HR area with two independent causes for the same leak.
set -e
mkdir -p /srv/hr/payroll
printf 'name,iban,net_eur\nLiga Kalnina,LV80BANK0000435195001,4100\nJanis Ozols,LV12BANK0000111122223,2500\n' > /srv/hr/payroll/payroll-2026-12.csv
groupadd -f hr; useradd -m -s /bin/bash -G hr ilze 2>/dev/null || true; echo 'ilze:ilze' | chpasswd
usermod -aG hr www-data          # Apache reads as group hr, so fixing cause A does not hide cause B
chown -R root:hr /srv/hr; chmod 755 /srv/hr; chmod 2775 /srv/hr/payroll
chmod 664 /srv/hr/payroll/payroll-2026-12.csv          # cause A: world-readable file in world-traversable path
htpasswd -cbB /etc/apache2/hr.htpasswd ilze ilze >/dev/null 2>&1
htpasswd -bB  /etc/apache2/hr.htpasswd outsider outsider >/dev/null 2>&1
cat > /etc/apache2/conf-available/hr.conf <<'X'
Alias /hr /srv/hr/payroll
<Directory /srv/hr/payroll>
    Options Indexes
    AuthType Basic
    AuthName "HR"
    AuthUserFile /etc/apache2/hr.htpasswd
    <RequireAny>
        Require user ilze
        Require ip 10.54.0.0/24
    </RequireAny>
</Directory>
X
a2enconf -q hr >/dev/null && systemctl reload apache2
echo "10.54.0.20 - - [05/Dec/2026:07:41:02 +0000] \"GET /hr/payroll-2026-12.csv HTTP/1.1\" 200 141 \"-\" \"curl/8.5.0\"" >> /var/log/apache2/skills-access.log
