# 手机端部署（Termux）

不用电脑跑 Docker，直接让旧安卓手机当日历服务器。

## 一次性安装

1. 手机安装 **Termux**（从 F-Droid 或 GitHub termux-app 的 release 下载，**不要用 Play 商店版**，已停更）
2. 打开 Termux，执行：

`sh
pkg update -y
pkg install -y git
git clone https://github.com/ChinaSyy/kindle-calendar.git
cd kindle-calendar
sh phone/termux-install.sh
`

安装约 5~10 分钟（pillow 编译较慢）。

## 每次启动

`sh
sh ~/kindle-calendar/phone/start-kindle-server.sh
`

看到 Listening at 8080 即成功。

## 长期挂着要注意

- **Termux 保活**：系统设置 -> 应用 -> Termux -> 电池 -> 设为「无限制/不优化」
- **开机自启**：再装一个 **Termux:Boot** 应用（安装脚本已把启动脚本放到 termux boot 目录），重启手机后服务自动拉起
- **固定手机 IP**：在小米路由器管理页把手机的 IP/MAC 绑定为 192.168.31.178，防止 IP 变了 Kindle 连不上
- **密钥（可选）**：管理页密码和 IQAir key 写到 ~/kindle-calendar-phone.env（格式见 start 脚本注释），不进 Git；不写也能正常渲染日历（AQI 自动回退 Open-Meteo）

## Kindle 侧

Kindle 上的日历已配置为优先连 192.168.31.178:8080，连不上自动试 10.10.238.103:8080（电脑），无需改动。
