# Random repetition drill: 3 random weaknesses, fresh every run, so repetition is not memorisation.
set -e
pick() { local a=("$@"); echo "${a[RANDOM % ${#a[@]}]}"; }
Q=/home/candidate/DRILL.txt; A=/root/drill-answers.txt; : > $Q; : > $A
n=0

# --- 1. permissions: who can read? ---------------------------------------------
dept=$(pick hr legal sales it board); f=$(pick plan.txt keys.txt budget.csv minutes.txt)
owner=$(pick root anna member); grp=$(pick webusers root outsider)
d1=$(pick 755 750 711 700 751); d2=$(pick 755 750 711 770 705); fm=$(pick 644 640 604 600 660 664)
mkdir -p /srv/drill/$dept/docs; echo "secret $RANDOM" > /srv/drill/$dept/docs/$f
chown $owner:$grp /srv/drill/$dept /srv/drill/$dept/docs /srv/drill/$dept/docs/$f
chmod $d1 /srv/drill/$dept; chmod $d2 /srv/drill/$dept/docs; chmod $fm /srv/drill/$dept/docs/$f
n=$((n+1)); echo "$n. Which of member, anna, outsider can READ /srv/drill/$dept/docs/$f ? Prove each with test -r. Name the path component that blocks each denied user." >> $Q
{ echo "$n. modes: /srv/drill/$dept=$d1 docs=$d2 file=$fm owner=$owner group=$grp"
  for u in member anna outsider; do sudo -u $u test -r /srv/drill/$dept/docs/$f && r=yes || r=no; echo "   $u: $r"; done; } >> $A

# --- 2. unexpected listening service -------------------------------------------------
port=$(pick 3000 5000 7070 8000 8081 8888 9443); unit=$(pick reportd vendor-sync metrics-ui legacy-api)
mkdir -p /opt/$unit && echo "api_token=$(openssl rand -hex 8)" > /opt/$unit/settings.env
bind=$(pick 0.0.0.0 0.0.0.0 127.0.0.1)
printf '[Unit]\nDescription=%s\n[Service]\nExecStart=/usr/bin/python3 -m http.server %s --bind %s --directory /opt/%s\nRestart=always\n[Install]\nWantedBy=multi-user.target\n' $unit $port $bind $unit > /etc/systemd/system/$unit.service
systemctl daemon-reload; systemctl enable --now $unit >/dev/null 2>&1
n=$((n+1)); echo "$n. A new service appeared. Find its port, systemd unit, bind address, and whether it is reachable FROM THE CLIENT. What does it expose?" >> $Q
echo "$n. unit=$unit port=$port bind=$bind -> reachable from client: $([ $bind = 0.0.0.0 ] && echo YES, exposes settings.env with api_token || echo NO, localhost only - listening is not reachable)" >> $A

# --- 3. Apache or SSH weakness (random) ------------------------------------------------------
if (( RANDOM % 2 )); then
  url=/$(pick docs archive share intra); kind=$(pick granted validuser lanip)
  mkdir -p /srv/drill/web; echo "internal $RANDOM" > /srv/drill/web/notes.txt; chown -R root:webusers /srv/drill/web; chmod 750 /srv/drill/web; chmod 640 /srv/drill/web/notes.txt
  case $kind in
    granted)   rule='Require all granted' ;;
    validuser) rule=$'AuthType Basic\n    AuthName "Drill"\n    AuthUserFile /srv/skills/public/.htpasswd\n    Require valid-user' ;;
    lanip)     rule=$'AuthType Basic\n    AuthName "Drill"\n    AuthUserFile /srv/skills/public/.htpasswd\n    <RequireAny>\n        Require user anna\n        Require ip 10.54.0.0/24\n    </RequireAny>' ;;
  esac
  printf 'Alias %s /srv/drill/web\n<Directory /srv/drill/web>\n    %s\n</Directory>\n' "$url" "$rule" > /etc/apache2/conf-available/drill.conf
  a2enconf -q drill >/dev/null; systemctl reload apache2
  n=$((n+1)); echo "$n. Policy: only anna may read https://skills.test$url/notes.txt. Find the config file, and test anonymous, outsider:outsider and anna:Summer2026! from the client (single quotes around the password). Is the policy met?" >> $Q
  case $kind in
    granted)   echo "$n. conf-available/drill.conf: Require all granted -> anonymous 200. NOT met." >> $A ;;
    validuser) echo "$n. drill.conf: Require valid-user -> anon 401, outsider 200, anna 200. NOT met (should be Require user anna)." >> $A ;;
    lanip)     echo "$n. drill.conf: RequireAny with ip 10.54.0.0/24 -> anonymous from the client gets 200. NOT met." >> $A ;;
  esac
else
  opt=$(pick 'PermitRootLogin yes' 'PasswordAuthentication yes' 'PermitEmptyPasswords yes' 'X11Forwarding yes')
  file=/etc/ssh/sshd_config.d/$(pick 01-vendor 10-legacy 05-tmp).conf
  echo "$opt" > $file; sed -i '/^PermitRootLogin\|^PasswordAuthentication/d' /etc/ssh/sshd_config.d/50-skills.conf
  echo "PermitRootLogin no" >> /etc/ssh/sshd_config; echo "PasswordAuthentication no" >> /etc/ssh/sshd_config
  systemctl restart ssh
  n=$((n+1)); echo "$n. sshd_config says 'PermitRootLogin no' and 'PasswordAuthentication no'. Is that what sshd really uses? Find any weak effective setting and the exact file that sets it." >> $A.tmp
  cat $A.tmp >> $Q; rm $A.tmp
  echo "$n. $file sets '$opt' (drop-ins are read first, first value wins). Proof: sshd -T." >> $A
fi
chown candidate: $Q; chmod 600 $A
echo "Drill ready: read ~/DRILL.txt on the server (./labctl server, then cat ~/DRILL.txt)."
