#!/bin/bash
# verify-connectivity.sh
# Checks that the router, the second PC and the cellphone answer ping, and that the
# router's web page asks for a login. Run it from Host A after the lab is configured.
#
# Usage: ./verify-connectivity.sh [router_ip] [host_b_ip] [phone_ip]
# Example: ./verify-connectivity.sh 172.31.1.1 172.31.1.6 172.31.1.7
#
# Written by: Avraham Abel

ROUTER=${1:-172.31.1.1}
HOST_B=${2:-172.31.1.6}
PHONE=${3:-172.31.1.7}

pass=0
fail=0

# Prints [ OK ] or [FAIL] for a check and counts the result
check() {
  if [ "$1" -eq 0 ]; then
    printf '[ OK ]   %s\n' "$2"
    pass=$((pass + 1))
  else
    printf '[FAIL]   %s\n' "$2"
    fail=$((fail + 1))
  fi
}

# Splash banner
printf '#%.0s' {1..50}; echo
echo "  Linksys router lab: connectivity check"
echo "  Router: $ROUTER  Host B: $HOST_B  Phone: $PHONE"
printf '#%.0s' {1..50}; echo
echo

# 1. Ping the router (default gateway)
echo "1. Router"
ping -c 3 -W 2 "$ROUTER" > /dev/null 2>&1
check $? "Router answers ping ($ROUTER)"

# 2. Router web page (expects a login prompt: HTTP 401, or 200 if no password is set)
echo "2. Router web interface"
code=$(curl -s -o /dev/null -m 5 -w '%{http_code}' "http://$ROUTER/" 2>/dev/null)
[ "$code" = "401" ] || [ "$code" = "200" ]
check $? "Web page responds (HTTP $code; 401 means the login prompt is working)"

# 3. Ping the wireless PC
echo "3. Host B (wireless PC)"
ping -c 3 -W 2 "$HOST_B" > /dev/null 2>&1
check $? "Host B answers ping ($HOST_B)"

# 4. Ping the cellphone
echo "4. Cellphone"
ping -c 3 -W 2 "$PHONE" > /dev/null 2>&1
check $? "Cellphone answers ping ($PHONE)"

# Summary
echo
echo "Result: $pass passed, $fail failed"
exit "$fail"
