source "$(dirname "$0")/lib.sh"; source "$(dirname "$0")/parts.sh"
fw_part
echo "Still working after firewall?"
t 2 "member still gets /secure over HTTPS" is_code "-u member:member123 https://skills.test/secure/report.txt" 200
total
