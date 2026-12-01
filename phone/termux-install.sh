#!/data/data/com.termux/files/usr/bin/sh
# Kindle 天气台历服务器 - Termux 一键安装（手机端，只需跑一次）
# 用法：在 Termux 里 cd 到仓库根目录后执行:  sh phone/termux-install.sh
set -e

echo '=== 更新软件源 ==='
pkg update -y

echo '=== 安装 Python / git / pillow ==='
pkg install -y python git python-pillow clang || pkg install -y python git
python -c 'import PIL' 2>/dev/null || pip install --no-cache-dir pillow

echo '=== 安装 Python 依赖 ==='
pip install --no-cache-dir flask pyyaml requests tzdata oss2 lunar-python icalendar recurring-ical-events gunicorn

echo '=== 准备数据目录与开机自启 ==='
cd $HOME/kindle-calendar
mkdir -p data
mkdir -p $HOME/.termux/boot
cp phone/start-kindle-server.sh $HOME/.termux/boot/

echo ''
echo '=== 安装完成！==='
echo '启动服务:  sh $HOME/kindle-calendar/phone/start-kindle-server.sh'