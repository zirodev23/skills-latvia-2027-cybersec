# shared helpers for checks: PASS/FAIL with points
read -ra DCA <<< "$DC"
SCORE=0; MAX=0
on_client() { "${DCA[@]}" exec -T client bash -c "$1"; }
on_server() { "${DCA[@]}" exec -T server bash -c "$1"; }
t() { # t POINTS "description" command...
  local pts=$1 desc=$2; shift 2; MAX=$((MAX+pts))
  if "$@" >/dev/null 2>&1; then SCORE=$((SCORE+pts)); printf '  PASS %2s  %s\n' "$pts" "$desc"
  else printf '  FAIL %2s  %s\n' "$pts" "$desc"; fi
}
http_code() { on_client "curl -s -o /dev/null -w '%{http_code}' --cacert ~/skills.crt --max-time 5 $1"; }
is_code() { [[ $(http_code "$1") == "$2" ]]; }
port_closed() { ! on_client "nc -z -w 2 10.54.0.10 $1"; }
on_office() { "${DCA[@]}" exec -T office bash -c "$1"; }
office_open() { on_office "nc -z -w 2 10.54.0.10 $1"; }
office_closed() { ! on_office "nc -z -w 2 10.54.0.10 $1"; }
port_open() { on_client "nc -z -w 2 10.54.0.10 $1"; }
total() { echo; echo "  SCORE: $SCORE / $MAX"; }
code_in() { [[ $(http_code "$1") =~ $2 ]]; }
not() { ! "$@"; }
both_open() { port_open "$1" && office_open "$1"; }
both_closed() { port_closed "$1" && office_closed "$1"; }
