#!/bin/bash
# Cài server chạy ngầm trên Linux bằng systemd (user service, không cần sudo).
# - Tự bật lại nếu server bị tắt bất ngờ.
# - Bật "linger" để server chạy ngay khi máy khởi động, không cần đăng nhập.
# - Tự mở cổng trên tường lửa (ufw hoặc firewalld) cho các dải mạng nội bộ.
# - Tự kiểm tra server trả lời được qua địa chỉ IP mạng nội bộ.
# Bỏ qua bước tường lửa: NO_FIREWALL=1 bash autostart/install-linux.sh
# Gỡ: bash autostart/uninstall-linux.sh
set -euo pipefail

SERVICE="dua-ngua-server"
PORT="${1:-7101}"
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

# Dừng bản cũ (nếu cài lại), rồi kiểm tra cổng có bị chương trình khác chiếm không.
systemctl --user stop "$SERVICE" 2>/dev/null || true
# Thử chiếm cổng bằng Node (không cần công cụ ss/netstat).
if ! "$NODE" -e 'const s=require("net").createServer();s.once("error",()=>process.exit(1));s.listen(+process.argv[1],"0.0.0.0",()=>s.close(()=>process.exit(0)))' "$PORT"; then
  echo "✘ Cổng $PORT đang bị chương trình khác dùng. Tắt nó đi hoặc chọn cổng khác:" >&2
  echo "  bash autostart/install-linux.sh 8081" >&2
  exit 1
fi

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

# Địa chỉ IPv4 mạng nội bộ của máy (bỏ qua card ảo của Docker/VM).
lan_ips() {
  if command -v ip >/dev/null; then
    ip -4 -o addr show scope global 2>/dev/null \
      | awk '$2 !~ /^(docker|br-|veth|virbr|lxc|cni|flannel|tun|tailscale|wg)/ {split($4,a,"/"); print a[1]}'
  else
    hostname -I 2>/dev/null | tr ' ' '\n' | grep -E '^[0-9.]+$' || true
  fi
}

# Mở cổng cho các dải IP nội bộ (10.x, 172.16-31.x, 192.168.x), không mở ra Internet.
open_firewall() {
  if [ "${NO_FIREWALL:-0}" = 1 ]; then
    echo "• Bỏ qua bước tường lửa (NO_FIREWALL=1)."
    return
  fi
  if command -v ufw >/dev/null; then
    echo "• Kiểm tra tường lửa ufw (có thể hỏi mật khẩu sudo)..."
    local st
    if ! st="$(sudo ufw status 2>/dev/null)"; then
      echo "⚠ Không chạy được sudo. Tự mở cổng bằng: sudo ufw allow $PORT/tcp"
      return
    fi
    if printf '%s' "$st" | grep -q "Status: active"; then
      for net in 10.0.0.0/8 172.16.0.0/12 192.168.0.0/16; do
        sudo ufw allow proto tcp from "$net" to any port "$PORT" comment "Dua Ngua game" >/dev/null
      done
      echo "✔ Đã mở cổng $PORT trên ufw cho mạng nội bộ."
    else
      echo "✔ ufw đang tắt, không cần mở cổng."
    fi
  elif command -v firewall-cmd >/dev/null && firewall-cmd --state 2>/dev/null | grep -q running; then
    echo "• Mở cổng trên firewalld (có thể hỏi mật khẩu sudo)..."
    if sudo firewall-cmd --permanent --add-port="$PORT/tcp" >/dev/null && sudo firewall-cmd --reload >/dev/null; then
      echo "✔ Đã mở cổng $PORT trên firewalld."
    else
      echo "⚠ Không mở được. Tự chạy: sudo firewall-cmd --permanent --add-port=$PORT/tcp && sudo firewall-cmd --reload"
    fi
  else
    echo "✔ Không thấy ufw/firewalld đang bật, không cần mở cổng."
  fi
}

# Gọi thử server qua địa chỉ IP (giống cách máy khác truy cập), chờ tối đa 10 giây.
# Header X-Dua-Ngua xác nhận đúng là server game trả lời, không phải chương trình khác.
check_http() {
  "$NODE" -e '
    const url = process.argv[1];
    require("http").get(url, { timeout: 2000 }, r => process.exit(r.statusCode === 200 && r.headers["x-dua-ngua"] ? 0 : 1))
      .on("error", () => process.exit(1)).on("timeout", () => process.exit(1));
  ' "$1"
}

systemctl --user daemon-reload
systemctl --user enable "$SERVICE" >/dev/null 2>&1
systemctl --user restart "$SERVICE"

if loginctl enable-linger "$USER" 2>/dev/null; then
  echo "✔ Server sẽ chạy ngay khi máy khởi động, không cần đăng nhập."
else
  echo "⚠ Không bật được linger, server sẽ chạy sau khi bạn đăng nhập."
  echo "  Muốn chạy cả khi chưa đăng nhập: sudo loginctl enable-linger $USER"
fi

open_firewall

mapfile -t IPS < <(lan_ips)
TARGET="http://${IPS[0]:-127.0.0.1}:$PORT/"
ok=0
for _ in $(seq 1 10); do
  if check_http "$TARGET"; then ok=1; break; fi
  sleep 1
done

echo
if [ "$ok" = 1 ]; then
  echo "✔ Đã cài xong, server trả lời tại $TARGET"
  echo
  echo "Link gửi cho mọi người:"
  for ip in "${IPS[@]}"; do echo "   http://$ip:$PORT"; done
  [ "${#IPS[@]}" -gt 1 ] && echo "   (máy có nhiều mạng: chọn địa chỉ cùng dải với mạng công ty)"
else
  echo "✘ Server chưa trả lời tại $TARGET. Log gần nhất:" >&2
  journalctl --user -u "$SERVICE" -n 20 --no-pager -o cat >&2 2>/dev/null || true
  exit 1
fi
echo
echo "Xem trạng thái: systemctl --user status $SERVICE"
echo "Nếu máy khác vẫn không vào được: kiểm tra 2 máy cùng mạng (không phải Wi-Fi khách),"
echo "và hỏi IT xem mạng có chặn kết nối giữa các máy không."
