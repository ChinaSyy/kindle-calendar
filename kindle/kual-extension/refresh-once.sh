#!/bin/sh
# 安全刷新：保留现有缓存，标记下一轮全量更新，然后通过标准启动器重启。
# 旧实现会先停止 GUI 再同步联网；网络失败时只能留下白屏。

DASH_DIR="/mnt/us/kindle-calendar"
STATE_DIR="$DASH_DIR/state"
SCRIPT_DIR="$(dirname "$0")"

mkdir -p "$STATE_DIR"
rm -f "$STATE_DIR"/*.fetchetag "$STATE_DIR/fetching" "$STATE_DIR/fetch.status" 2>/dev/null
: > "$STATE_DIR/want.full"

exec "$SCRIPT_DIR/start.sh"
