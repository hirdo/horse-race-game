#!/bin/bash
# Gỡ server chạy ngầm trên Linux. Không tắt linger vì có thể bạn đang dùng cho việc khác.
set -euo pipefail
SERVICE="dua-ngua-server"
UNIT="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user/$SERVICE.service"
systemctl --user disable --now "$SERVICE" 2>/dev/null || true
rm -f "$UNIT"
systemctl --user daemon-reload
echo "Đã gỡ. Server sẽ không tự bật nữa."
