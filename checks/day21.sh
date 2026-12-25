source "$(dirname "$0")/lib.sh"; source "$(dirname "$0")/parts.sh"
echo "FULL REHEARSAL - Task 2 part"; echo
files_part; web_part; ssh_part; fw_part
echo "Finance additions"
t 3 "/finance not anonymous (401/403/404)"   code_in https://skills.test/finance/ledger.csv '^(401|403|404)$'
t 3 "outsider cannot read or write /srv/finance" on_server "! sudo -u outsider test -r /srv/finance/ledger.csv && ! sudo -u outsider test -w /srv/finance"
t 2 "karlis can still read ledger"           on_server "sudo -u karlis test -r /srv/finance/ledger.csv"
t 2 "8443 backup-api blocked from both PCs"  both_closed 8443
t 1 "backup-api still running (not stopped)" on_server "systemctl is-active -q backup-api"
t 3 "PermitEmptyPasswords no (effective)"    on_server "/usr/sbin/sshd -T | grep -qx 'permitemptypasswords no'"
export_part; total
