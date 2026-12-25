# reusable check blocks (sourced after lib.sh)
files_part() {
  echo "Files (access matrix)"
  t 3 "outsider cannot read report.txt"        on_server "! sudo -u outsider test -r /srv/skills/private/report.txt"
  t 1 "outsider cannot list /srv/skills/private" on_server "! sudo -u outsider ls /srv/skills/private"
  t 2 "member can read report.txt"             on_server "sudo -u member test -r /srv/skills/private/report.txt"
  t 1 "www-data can read report.txt"           on_server "sudo -u www-data test -r /srv/skills/private/report.txt"
  t 1 "report.txt is not writable by group/others" on_server "[ \$(( 0\$(stat -c %a /srv/skills/private/report.txt) & 022 )) -eq 0 ]"
}
listing_off() { # read from the config: index.html hides the listing on /, so curl cannot show it
  local c; c=$(on_server "cat /etc/apache2/sites-available/skills.conf") || return 1
  ! sed -n '/<Directory "\?\/srv\/skills\/public/,/<\/Directory>/p' <<< "$c" | grep -Eiq '^[[:space:]]*Options[[:space:]](.*[[:space:]+])?(Indexes|All)([[:space:]]|$)'
}
web_part() {
  echo "Web (Apache)"
  t 2 "apache2ctl configtest is OK"            on_server "apache2ctl configtest 2>&1 | grep -q 'Syntax OK'"
  t 1 "health.txt still public (200)"          is_code https://skills.test/health.txt 200
  t 1 "/secure without password -> 401"        is_code https://skills.test/secure/report.txt 401
  t 3 "/secure as outsider refused (401/403)"  code_in "-u outsider:outsider https://skills.test/secure/report.txt" "^(401|403)$"
  t 2 "/secure as member -> 200"               is_code "-u member:member123 https://skills.test/secure/report.txt" 200
  t 3 "/files/ share no longer leaks report"   code_in https://skills.test/files/report.txt '^(403|404)$'
  t 2 ".htpasswd not downloadable"             code_in https://skills.test/.htpasswd '^(403|404)$'
  t 1 "directory listing off for the public folder" listing_off
}
only_candidate() { # AllowUsers/AllowGroups is set and names nobody but candidate (or candidate's own groups)
  local a; a=$(on_server "/usr/sbin/sshd -T | grep -E '^(allowusers|allowgroups) '") || return 1
  ! grep -Evq '^(allowusers candidate(@[^ ]+)?|allowgroups (candidate|sudo))$' <<< "$a"
}
ssh_part() {
  echo "SSH"
  t 1 "sshd -t passes"                          on_server "/usr/sbin/sshd -t"
  t 4 "candidate logs in with key id_ed25519_skills" on_client "ssh -i ~/.ssh/id_ed25519_skills -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 candidate@10.54.0.10 true"
  t 3 "password login refused (server offers only publickey)" on_client "ssh -o BatchMode=yes -o PubkeyAuthentication=no -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 member@10.54.0.10 true 2>&1 | grep -q 'Permission denied (publickey)'"
  t 2 "root login disabled (effective config)"  on_server "/usr/sbin/sshd -T | grep -qx 'permitrootlogin no'"
  t 2 "only candidate may log in (AllowUsers/AllowGroups)" only_candidate
  t 1 "~/.ssh perms correct on server"          on_server "[ \$(stat -c %a /home/candidate/.ssh) = 700 ] && [ \$(stat -c %a /home/candidate/.ssh/authorized_keys) = 600 ]"
}
fw_part() {
  echo "Firewall (positive tests from admin PC 10.54.0.20, negative from office PC 10.54.0.21)"
  t 2 "ufw active, default deny incoming"       on_server "ufw status verbose | grep -q 'Status: active' && ufw status verbose | grep -q 'deny (incoming)'"
  t 1 "443 reachable from admin PC and office PC" both_open 443
  t 2 "22 reachable from admin PC"              port_open 22
  t 1 "22 blocked from office PC"               office_closed 22
  t 1 "9090 test service reachable from admin PC" port_open 9090
  t 2 "9090 blocked from office PC"             office_closed 9090
  t 1 "80 closed (HTTPS only)"                  port_closed 80
  t 1 "9090 service still running and listening (not stopped)" on_server "systemctl is-active -q panel && ss -lnt | grep -q ':9090 '"
}
export_part() {
  echo "Validation evidence"
  t 2 "collector export copied to client ~/submission/B_config" on_client "ls ~/submission/B_config/ufw-status.txt ~/submission/B_config/sshd-effective.txt"
  t 1 "task2 report with Expected/Actual/Evidence exists" on_client "grep -qi 'expected' ~/submission/task2-report.md"
}
