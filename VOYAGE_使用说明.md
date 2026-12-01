# Kindle Voyage 使用说明

这份改造版适配 Kindle Voyage（1072 × 1448），在上游已有的七日天气和 AQI 基础上，增加了可以在网页管理端直接填写的个人日程。

## 先说明架构

天气和 AQI 需要联网获取，因此程序分为两部分：

1. 云端或家中服务器运行本项目，负责获取天气、AQI、日程并生成图片。
2. 越狱后的 Kindle Voyage 通过 Wi-Fi 拉取图片并显示。

电脑不需要一直开机，但必须有一台可被 Kindle 访问的服务器。可用 Render，也可用自己的 Docker 主机或 VPS。

## Voyage 服务端设置

把 `.env.example` 复制为 `.env`，至少修改以下内容：

```env
LOCATION_NAME=你的城市
LATITUDE=你的纬度
LONGITUDE=你的经度
TIMEZONE=Asia/Shanghai
SCREEN_WIDTH=1072
SCREEN_HEIGHT=1448
ADMIN_PASSWORD=你自己设置的管理密码
SECRET_KEY=一段足够长的随机字符串
```

Docker 启动命令：

```bash
docker compose up -d
```

启动后先用浏览器确认：

- 画面：`http://服务器地址:8080/dashboard.png`
- 管理端：`http://服务器地址:8080/admin`

公网 Render 部署方法见主项目 `README.md`。

## 设置七日天气和 AQI

进入管理端后：

1. 在“城市”中搜索并保存所在地；经纬度决定天气和 AQI 数据。
2. 在“显示单位”中选择“中国 AQI”或“US AQI”。
3. 保持“一周”页面启用，它会显示未来七天天气。
4. “详情”页面的生活指数区域可显示 AQI、PM2.5、PM10 等内容；也可以在版面编辑器中添加相应数据积木。

AQI 与天气均由 Open-Meteo 提供，不需要另外申请密钥。

## 添加个人日程

进入管理端的“日程”分区，在“个人日程”下点“添加日程”：

1. 填写标题，例如“下午复诊”。
2. 选择日期。
3. 时间可以不填；不填会按全天日程显示。
4. 点页面顶部“保存并应用”。

个人日程最多 50 条，只保存在你自己的服务器 `data/settings.json` 中。它会进入未来七日事件列表，也会参与月历日程标记。普通个人日程不会触发纪念日装饰框。

要在屏幕上直接看到日程，需要在管理端打开某个页面的“编辑版面”，放入“日程”积木。建议放在“今日”页，或新建一个专门的日程页。若要在月历上显示小圆点，编辑“月历网格”积木并开启“日程标记”。

## Kindle Voyage 端

完成 WinterBreak 越狱，并安装 MRPI、KUAL、USBNetwork 后：

1. 将 `kindle/` 内的运行文件复制到 Kindle 的 `/mnt/us/kindle-calendar/`。
2. 把 `kindle/config.sh.example` 复制为 `kindle/config.sh`。
3. 修改其中两行：

```sh
API_URL="https://你的服务/api/v1/dashboard.env"
SERVER_URL="https://你的服务/dashboard.png"
```

4. 将 `kindle/kual-extension/` 的内容放入 `/mnt/us/extensions/kindle-calendar/`。
5. 通过 USBNetwork/SSH 执行一次权限设置：

```sh
chmod +x /mnt/us/kindle-calendar/*.sh /mnt/us/kindle-calendar/lib/*.sh
chmod +x /mnt/us/extensions/kindle-calendar/*.sh
```

之后在 KUAL 中打开 Kindle Calendar，点“启动台历”。

Voyage 与 PW3 同为 1072 × 1448；包内 `kindle/bin/fbink` 已是 Kindle ARM 版本。首次建议将 `TOUCH_MODE=auto`，确认触摸翻页正常后再改成 `force`。

## 常见问题

- 只有天气、看不到日程：在版面编辑器中放入“日程”积木，并保存应用。
- AQI 显示暂无：先确认城市经纬度正确；Open-Meteo 某些地点或时段可能暂时缺数。
- Kindle 拉不到画面：检查 Wi-Fi、服务 URL，以及 `/mnt/us/kindle-calendar/dash.log`。
- 画面尺寸不对：服务端必须设置 `SCREEN_WIDTH=1072`、`SCREEN_HEIGHT=1448`，改完后重启容器。
- Render 免费版首次刷新慢：服务休眠后冷启动通常要等几十秒。

