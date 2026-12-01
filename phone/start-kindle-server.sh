#!/data/data/com.termux/files/usr/bin/sh
# Kindle 天气台历服务器 - 启动脚本（手机端 Termux）
# 幂等：重复运行会先停掉旧实例再启动
cd $HOME/kindle-calendar

# 清掉残留的旧实例，避免 8080 端口占用
pkill -f gunicorn 2>/dev/null
pkill -f 'server.app' 2>/dev/null
sleep 1

# ---- 非敏感默认配置（按需修改） ----
export LOCATION_NAME='上海市杨浦区'
export LATITUDE=31.2596
export LONGITUDE=121.5261
export TIMEZONE='Asia/Shanghai'
export SCREEN_WIDTH=1072
export SCREEN_HEIGHT=1448
# 安卓系统自带 NotoSansCJK 字体，无需下载
export FONT_PATH='/system/fonts/NotoSansCJK-Regular.ttc'

# ---- 敏感配置（可选）：把密钥写到 $HOME/kindle-calendar-phone.env，不进 Git ----
# 文件内容示例：
#   export ADMIN_PASSWORD='你的管理页密码'
#   export SECRET_KEY='一长串随机字符'
#   export IQAIR_API_KEY='你的 IQAir key'
if [ -f $HOME/kindle-calendar-phone.env ]; then
    . $HOME/kindle-calendar-phone.env
fi

termux-wake-lock
echo '台历服务器启动中（端口 8081）'
echo 'Kindle 每小时来取一次页面；Ctrl+C 或关闭 Termux 停止'
exec gunicorn --bind 0.0.0.0:8081 --workers 1 --threads 2 --timeout 120 server.app:app