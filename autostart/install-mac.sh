#!/bin/bash
# Cài server tự chạy ngầm mỗi khi đăng nhập macOS (LaunchAgent, không cần sudo).
# Tự bật lại nếu server bị tắt bất ngờ. Gỡ: bash autostart/uninstall-mac.sh
set -euo pipefail

LABEL="com.duangua.server"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
GAME_DIR="$(cd "$(dirname "$0")/.." && pwd)"
NODE="$(command -v node || true)"

if [ -z "$NODE" ]; then
  echo "Chưa có Node.js. Tải tại https://nodejs.org rồi chạy lại." >&2
  exit 1
fi

# Escape ký tự đặc biệt XML trong đường dẫn.
xml() { printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'; }

mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>$(xml "$NODE")</string>
    <string>$(xml "$GAME_DIR/server.js")</string>
  </array>
  <key>WorkingDirectory</key><string>$(xml "$GAME_DIR")</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>$(xml "$GAME_DIR/autostart/server.log")</string>
  <key>StandardErrorPath</key><string>$(xml "$GAME_DIR/autostart/server.log")</string>
</dict>
</plist>
PLIST

launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"
sleep 1
echo "Đã cài xong! Server đang chạy ngầm và tự bật mỗi khi đăng nhập."
echo "Link gửi cho mọi người:"
grep -E "http://" "$GAME_DIR/autostart/server.log" | tail -n 5 || echo "  (xem file $GAME_DIR/autostart/server.log)"
