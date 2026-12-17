#!/bin/bash
# Gỡ tự khởi động trên macOS và tắt server đang chạy ngầm.
set -euo pipefail
PLIST="$HOME/Library/LaunchAgents/com.duangua.server.plist"
if [ -f "$PLIST" ]; then
  launchctl unload "$PLIST" 2>/dev/null || true
  rm -f "$PLIST"
fi
echo "Đã gỡ. Server sẽ không tự bật nữa."
