#!/bin/bash
# Builds the BASELINE scenario. Weaknesses are deliberate - see instructor/answers.md
set -e
B=/opt/lab-build

# --- accounts ---------------------------------------------------------------
groupadd webusers
useradd -m -s /bin/bash -G sudo candidate && echo 'candidate:candidate' | chpasswd
useradd -m -s /bin/bash -G webusers member && echo 'member:member123' | chpasswd
useradd -m -s /bin/bash outsider && echo 'outsider:outsider' | chpasswd
useradd -m -s /bin/bash -G webusers anna && echo 'anna:Summer2026!' | chpasswd
echo 'root:toor' | chpasswd
usermod -aG webusers www-data
echo 'candidate ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/candidate && chmod 440 /etc/sudoers.d/candidate

# --- web content --------------------------------------------------------------
mkdir -p /srv/skills/public /srv/skills/private /srv/skills/panel
echo 'OK' > /srv/skills/public/health.txt
echo '<h1>Skills Ltd intranet</h1><p>Internal use only.</p>' > /srv/skills/public/index.html
cp $B/report.txt /srv/skills/private/report.txt
cp $B/salaries.csv /srv/skills/private/salaries.csv
chown -R root:webusers /srv/skills/private
chmod 755 /srv/skills/private                 # W1: world can enter + list
chmod 644 /srv/skills/private/report.txt      # W1: world-readable
chmod 640 /srv/skills/private/salaries.csv
echo '<h1>Monitoring panel</h1><p>status: green</p>' > /srv/skills/panel/index.html
echo 'db_password=Winter2026' > /srv/skills/panel/config.ini   # W6: secret on exposed panel

# BasicAuth users (W4: htpasswd lives inside the web root)
htpasswd -cbB /srv/skills/public/.htpasswd member member123
htpasswd -bB  /srv/skills/public/.htpasswd anna 'Summer2026!'
htpasswd -bB  /srv/skills/public/.htpasswd outsider outsider
printf 'webusers: member anna\n' > /etc/apache2/skills-groups

# --- TLS for skills.test --------------------------------------------------------
openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj '/CN=skills.test' \
  -addext 'subjectAltName=DNS:skills.test' \
  -keyout /etc/ssl/private/skills.key -out /etc/ssl/certs/skills.crt 2>/dev/null
mkdir -p /usr/local/share/lab && cp /etc/ssl/certs/skills.crt /usr/local/share/lab/skills.crt

# --- Apache ---------------------------------------------------------------------
a2enmod -q ssl authz_groupfile headers >/dev/null
a2dissite -q 000-default >/dev/null
cp $B/skills.conf /etc/apache2/sites-available/skills.conf
a2ensite -q skills >/dev/null
sed -i 's/^ServerTokens .*/ServerTokens Full/; s/^ServerSignature .*/ServerSignature On/' /etc/apache2/conf-available/security.conf
echo 'ServerName skills.test' > /etc/apache2/conf-available/servername.conf && a2enconf -q servername >/dev/null
cp $B/skills-access.log /var/log/apache2/skills-access.log

# --- "monitoring panel" on 9090 (W6) -------------------------------------------------
cp $B/panel.service /etc/systemd/system/panel.service
systemctl enable panel.service >/dev/null 2>&1

# --- SSH (W7) --------------------------------------------------------------------------
cat > /etc/ssh/sshd_config.d/50-skills.conf <<'X'
PermitRootLogin yes
PasswordAuthentication yes
X
systemctl enable ssh >/dev/null 2>&1 || true
systemctl enable apache2 rsyslog >/dev/null 2>&1

# --- UFW installed but inactive ------------------------------------------------------
sed -i 's/^ENABLED=.*/ENABLED=no/' /etc/ufw/ufw.conf

# --- collector (Task 2 export) ---------------------------------------------------------
install -m 755 $B/skills-export-b /usr/local/sbin/skills-export-b
# lab helpers that scenario scripts use
systemctl mask systemd-resolved.service getty@tty1.service >/dev/null 2>&1 || true
