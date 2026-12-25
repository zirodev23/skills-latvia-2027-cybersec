source "$(dirname "$0")/lib.sh"
echo "SSH keys"
t 2 "key ~/.ssh/id_ed25519_skills exists on client" on_client "test -f ~/.ssh/id_ed25519_skills && test -f ~/.ssh/id_ed25519_skills.pub"
t 2 "private key is mode 600" on_client "[ \$(stat -c %a ~/.ssh/id_ed25519_skills) = 600 ]"
t 2 "public key is in candidate's authorized_keys" on_server "k=\$(cat); [ -n \"\$k\" ] && grep -qF \"\$k\" /home/candidate/.ssh/authorized_keys" < <(on_client "cut -d' ' -f2 ~/.ssh/id_ed25519_skills.pub 2>/dev/null")
t 4 "key login works" on_client "ssh -i ~/.ssh/id_ed25519_skills -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 candidate@10.54.0.10 true"
total
