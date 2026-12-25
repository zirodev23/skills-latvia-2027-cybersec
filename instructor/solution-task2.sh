#!/bin/bash
# Reference solution for Day 15 (baseline). Instructor only. Run: ./instructor/solution-task2.sh
set -e
DC=(docker compose -f "$(dirname "$0")/../lab/compose.yml")
S() { "${DC[@]}" exec -T server bash -c "$1"; }
C() { "${DC[@]}" exec -T client bash -c "$1"; }
# files
S 'chmod 750 /srv/skills/private && chmod 640 /srv/skills/private/report.txt'
# apache
S 'cp /etc/apache2/sites-available/skills.conf /root/skills.conf.bak
   mv /srv/skills/public/.htpasswd /etc/apache2/skills.htpasswd && chown root:www-data /etc/apache2/skills.htpasswd && chmod 640 /etc/apache2/skills.htpasswd
   python3 - <<X
p="/etc/apache2/sites-available/skills.conf"; s=open(p).read()
s=s.replace("/srv/skills/public/.htpasswd","/etc/apache2/skills.htpasswd").replace("Require valid-user","Require group webusers")
s=s.replace("Options Indexes FollowSymLinks","Options -Indexes")
a=s.index("        # \"temporary\", so the web team"); e="        </Files>\n"; s=s[:a]+s[s.index(e,a)+len(e):]
start=s.index("    # Old share"); end=s.index("</VirtualHost>", start)
s=s[:start]+"    <Directory /srv/skills/private>\n        Options -Indexes\n        Require all granted\n    </Directory>\n"+s[end:]
open(p,"w").write(s)
X
   apache2ctl configtest && systemctl reload apache2'
# ssh key
C 'test -f ~/.ssh/id_ed25519_skills || ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519_skills'
PUB=$(C 'cat ~/.ssh/id_ed25519_skills.pub')
S "install -d -m 700 -o candidate -g candidate /home/candidate/.ssh && echo '$PUB' > /home/candidate/.ssh/authorized_keys && chown candidate: /home/candidate/.ssh/authorized_keys && chmod 600 /home/candidate/.ssh/authorized_keys"
S 'printf "PermitRootLogin no\nPasswordAuthentication no\nKbdInteractiveAuthentication no\nAllowUsers candidate\n" > /etc/ssh/sshd_config.d/50-skills.conf && /usr/sbin/sshd -t && systemctl restart ssh'
# firewall (9090 test service stays running)
S 'ufw default deny incoming; ufw allow from 10.54.0.20 to any port 22 proto tcp; ufw allow from 10.54.0.20 to any port 9090 proto tcp; ufw allow 443/tcp; ufw --force enable' >/dev/null
# evidence
S 'mkdir -p /home/candidate/submission && skills-export-b /home/candidate/submission && chown -R candidate: /home/candidate/submission' >/dev/null
C 'mkdir -p ~/submission && scp -q -o StrictHostKeyChecking=accept-new -i ~/.ssh/id_ed25519_skills -r candidate@10.54.0.10:submission/B_config ~/submission/ && printf "| Area | Expected | Actual | Evidence |\n" > ~/submission/task2-report.md'
echo done
