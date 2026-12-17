#!/bin/bash
# Gỡ server chạy ngầm trên Linux và đóng cổng tường lửa đã mở lúc cài.
# Không tắt linger vì có thể bạn đang dùng cho việc khác.
set -euo pipefail
SERVICE="dua-ngua-server"
UNIT="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/$SERVICE.service"

PORT=""
if [ -f "$UNIT" ]; then
  PORT="$(sed -n 's/^ExecStart=.* \([0-9][0-9]*\)$/\1/p' "$UNIT")"
fi

systemctl --user disable --now "$SERVICE" 2>/dev/null || true
rm -f "$UNIT"
systemctl --user daemon-reload

if [ -n "$PORT" ] && [ "${NO_FIREWALL:-0}" != 1 ]; then
  if command -v ufw >/dev/null && sudo ufw status 2>/dev/null | grep -q "Status: active"; then
    for net in 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16; do
      sudo ufw delete allow proto tcp from "$net" to any port "$PORT" >/dev/null 2>&1 || true
    done
    echo "Đã đóng cổng $PORT trên ufw."
  elif command -v firewall-cmd >/dev/null && firewall-cmd --state 2>/dev/null | grep -q running; then
    sudo firewall-cmd --permanent --remove-port="$PORT/tcp" >/dev/null 2>&1 && sudo firewall-cmd --reload >/dev/null 2>&1 || true
    echo "Đã đóng cổng $PORT trên firewalld."
  fi
fi
echo "Đã gỡ. Server sẽ không tự bật nữa."
