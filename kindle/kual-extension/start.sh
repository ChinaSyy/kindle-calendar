#!/bin/sh
DASH_DIR="/mnt/us/kindle-calendar"
PIDFILE="$DASH_DIR/dash.pid"

mkdir -p "$DASH_DIR"
chmod +x "$DASH_DIR/dash.sh" 2>/dev/null

if [ -f "$PIDFILE" ]; then
    old_pid="$(cat "$PIDFILE" 2>/dev/null)"
    old_cmd=""
    [ -n "$old_pid" ] && old_cmd="$(tr '\000' ' ' < "/proc/$old_pid/cmdline" 2>/dev/null)"
    case "$old_cmd" in
        *"$DASH_DIR/dash.sh"*) kill "$old_pid" 2>/dev/null; sleep 1 ;;
    esac
    rm -f "$PIDFILE"
fi

# KUAL 随 framework 退出时会结束普通前台/后台子进程。Kindle 自带的
# start-stop-daemon 会把启动任务真正脱离 KUAL；延迟 5 秒等桌面恢复动作完成，
# 随后 dash.sh 再停止 framework 并独占屏幕。
if command -v start-stop-daemon >/dev/null 2>&1; then
    start-stop-daemon -S -b -m -p "$PIDFILE" -x /bin/sh -- \
        -c 'sleep 5; exec "$1"' sh "$DASH_DIR/dash.sh"
else
    # 极旧系统兜底；Voyage 固件正常具有 start-stop-daemon。
    nohup sh -c 'sleep 5; exec "$1"' sh "$DASH_DIR/dash.sh" \
        >> "$DASH_DIR/dash.log" 2>&1 &
    echo $! > "$PIDFILE"
fi
exit 0
