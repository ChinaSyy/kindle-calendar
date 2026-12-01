#!/data/data/com.termux/files/usr/bin/sh
# Kindle 天气台历服务器 - Termux 一键安装（手机端，只需跑一次）
# 用法：在 Termux 里 cd 到仓库根目录后执行:  sh phone/termux-install.sh
set -e

# 国内网络走清华 PyPI 镜像，避免直连超时
PIP_MIRROR='-i https://pypi.tuna.tsinghua.edu.cn/simple'

echo '=== 更新软件源 ==='
pkg update -y

echo '=== 安装 Python / git / pillow ==='
pkg install -y python git python-pillow clang || pkg install -y python git
python -c 'import PIL' 2>/dev/null || pip install $PIP_MIRROR --no-cache-dir pillow

echo '=== 安装编译工具链（pyyaml 在安卓上需要源码编译） ==='
pip install $PIP_MIRROR --no-cache-dir setuptools wheel
pip install $PIP_MIRROR --no-cache-dir --no-build-isolation pyyaml

echo '=== 安装其余 Python 依赖 ==='
pip install $PIP_MIRROR --no-cache-dir flask requests tzdata lunar-python icalendar recurring-ical-events gunicorn

echo '=== 可选：oss2（仅管理端上传图片用；安卓上因 Rust 依赖装不上，跳过不影响日历） ==='
pip install $PIP_MIRROR --no-cache-dir oss2 || echo 'oss2 安装失败，已跳过（日历功能不受影响）'

echo '=== 准备数据目录与开机自启 ==='
cd $HOME/kindle-calendar
mkdir -p data
mkdir -p $HOME/.termux/boot
cp phone/start-kindle-server.sh $HOME/.termux/boot/

echo ''
echo '=== 安装完成！==='
echo '启动服务:  sh $HOME/kindle-calendar/phone/start-kindle-server.sh'