#!/bin/bash
# Cài server chạy ngầm trên Linux bằng systemd (user service, không cần sudo).
# - Tự bật lại nếu server bị tắt bất ngờ.
# - Bật "linger" để server chạy ngay khi máy khởi động, không cần đăng nhập.
# Gỡ: bash autostart/uninstall-linux.sh
set -euo pipefail

SERVICE="dua-ngua-server"
PORT="${1:-8080}"
GAME_DIR="$(cd "$(dirname "$0")/.." && pwd)"
NODE="$(command -v node || true)"
UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
UNIT="$UNIT_DIR/$SERVICE.service"

if [ -z "$NODE" ]; then
  echo "Chưa có Node.js. Cài từ https://nodejs.org hoặc trình quản lý gói rồi chạy lại." >&2
  exit 1
fi
if ! command -v systemctl >/dev/null; then
  echo "Máy này không dùng systemd. Chạy tay bằng: node server.js" >&2
  exit 1
fi
case "$PORT" in (*[!0-9]*|'') echo "Cổng không hợp lệ: $PORT" >&2; exit 1;; esac

# systemd tách tham số theo khoảng trắng: bọc đường dẫn trong ngoặc kép, escape \ " và %.
q() { printf '"%s"' "$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/%/%%/g')"; }

mkdir -p "$UNIT_DIR"
cat > "$UNIT" <<UNIT
[Unit]
Description=Server game Dua Ngua (mang noi bo)

[Service]
WorkingDirectory=$(printf '%s' "$GAME_DIR" | sed 's/%/%%/g')
ExecStart=$(q "$NODE") $(q "$GAME_DIR/server.js") $PORT
Restart=on-failure
RestartSec=5
# Hạn chế quyền: server chỉ cần đọc thư mục game.
NoNewPrivileges=true

[Install]
WantedBy=default.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now "$SERVICE"
systemctl --user restart "$SERVICE"

if loginctl enable-linger "$USER" 2>/dev/null; then
  echo "✔ Server sẽ chạy ngay khi máy khởi động, không cần đăng nhập."
else
  echo "⚠ Không bật được linger, server sẽ chạy sau khi bạn đăng nhập."
  echo "  Muốn chạy cả khi chưa đăng nhập: sudo loginctl enable-linger $USER"
fi

sleep 1
echo
echo "Đã cài xong! Link gửi cho mọi người:"
journalctl --user -u "$SERVICE" -n 20 --no-pager -o cat 2>/dev/null | grep -E "http://" | tail -n 5 \
  || echo "  Xem bằng: journalctl --user -u $SERVICE -n 20"
echo
echo "Xem trạng thái: systemctl --user status $SERVICE"
echo "Nếu máy khác không vào được, mở cổng tường lửa, ví dụ: sudo ufw allow $PORT/tcp"
