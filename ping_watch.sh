#!/usr/bin/env bash

THRESHOLD_MS=100
FAIL_LIMIT=3
SLEEP_SEC=1

if [ $# -ge 1 ] && [ -n "$1" ]; then
  TARGET="$1"
else
  read -r -p "Enter host or IP to ping: " TARGET
  [ -z "$TARGET" ] && { echo "No target specified."; exit 1; }
fi

echo "Pinging $TARGET every ${SLEEP_SEC}s. Threshold: ${THRESHOLD_MS} ms. Ctrl+C to stop."

fail_count=0
while true; do
  ts=$(date +"%H:%M:%S")
  if out=$(ping -c 1 -W 1 "$TARGET" 2>&1); then
    rtt=$(awk -F'time=' '/time=/{print $2}' <<< "$out" | awk '{print $1}')
    echo "$ts  RTT=${rtt} ms"
    fail_count=0
awk -v r="$rtt" -v t="$THRESHOLD_MS" 'BEGIN{if(r>t) print "WARNING: RTT " r " ms > " t " ms"}'
  else
    echo "$ts  PING FAILED (no reply)"
    fail_count=$((fail_count+1))
    if [ "$fail_count" -ge "$FAIL_LIMIT" ]; then
      echo "ALERT: ${fail_count} consecutive ping failures to $TARGET"
    fi
  fi
  sleep "$SLEEP_SEC"
done
