# Full rehearsal: a finance area with fresh weaknesses on top of the baseline.
set -e
groupadd -f finance; useradd -m -s /bin/bash -G finance karlis 2>/dev/null || true; echo 'karlis:karlis' | chpasswd
mkdir -p /srv/finance
printf 'invoice,amount\n2026-118,48000\n2026-119,1200\n' > /srv/finance/ledger.csv
chown -R karlis:finance /srv/finance; chmod 777 /srv/finance; chmod 666 /srv/finance/ledger.csv
cat > /etc/apache2/conf-available/finance.conf <<'X'
Alias /finance /srv/finance
<Directory /srv/finance>
    Options Indexes
    Require all granted
</Directory>
X
a2enconf -q finance >/dev/null && systemctl reload apache2
cat > /etc/systemd/system/backup-api.service <<'X'
[Unit]
Description=Backup API (vendor)
[Service]
ExecStart=/usr/bin/python3 -m http.server 8443 --bind 0.0.0.0 --directory /srv/finance
Restart=always
[Install]
WantedBy=multi-user.target
X
systemctl daemon-reload && systemctl enable --now backup-api >/dev/null 2>&1
echo 'PermitEmptyPasswords yes' >> /etc/ssh/sshd_config.d/50-skills.conf
systemctl reload ssh || systemctl restart ssh
