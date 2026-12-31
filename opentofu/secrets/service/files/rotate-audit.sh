#!/usr/bin/env sh
# OpenBao sidecars rotate local audit files and ask servers to reopen them.
set -eu
umask 077

rotate_audit() {
  local log_path="$1" limit="$2" size server_pid index next
  if [ ! -f "$log_path" ]; then
    return
  fi
  stat -c %s "$log_path" > /tmp/audit-size
  read -r size < /tmp/audit-size
  if [ "$size" -lt "$limit" ]; then
    return
  fi
  read -r server_pid < /openbao/audit/bao.pid || [ -n "$server_pid" ]
  kill -0 "$server_pid"
  index=15
  while [ "$index" -gt 0 ]; do
    next=$((index + 1))
    if [ -f "$log_path.$index" ]; then
      mv "$log_path.$index" "$log_path.$next"
    fi
    index=$((index - 1))
  done
  mv "$log_path" "$log_path.1"
  if ! kill -HUP "$server_pid"; then
    mv "$log_path.1" "$log_path"
    exit 1
  fi
}

while true; do
  rotate_audit /openbao/audit/audit.log 67108864
  sleep 60
done
