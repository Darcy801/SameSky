# SameSky 同一天空

双人异地情侣心情气象台。异地的两个人各自记录今天的心情天气，配对后能看到对方那天的心情和一句话，也能看到四个时区城市真实天气聚合成的"世界今天的心情"。

## 下载安装

扫码直达 GitHub Release 页，下载 `app-release.apk` 安装到 Android 手机即可（无需应用商店）：

![Release 二维码](screenshots/qr_release.png)

Release 地址：https://github.com/Darcy801/SameSky/releases/latest


## 六个页面

- 我们的天空：我 / TA 两张卡片并置，显示心情、温度、当地时间和一句描述
- 记录今天：五种心情 + 80 字随笔，写入本地
- 世界今天的心情：上海、东京、伦敦、纽约的真实天气，聚合成晴 / 阴 / 雨比例条
- 回忆日历：月历上标出双方记录，点某天看双人对照卡（我的今天 / TA 写给你）和同频统计
- 配对：四位邀请码，可复制、重新生成、解除配对
- 设置：中 / 英 / 泰三语、我的城市、对方城市、世界心情开关、清空数据

## 运行截图

`screenshots/` 放了全部界面，按屏数一张不落：

| 文件 | 内容 |
| --- | --- |
| 01_home.png | 首页（中文、已配对、当天已记录） |
| 02_record.png | 记录今天，预填心情与随笔 |
| 03_memories.png | 回忆日历与双人对照卡 |
| 04_world.png | 世界今天的心情 |
| 05_pair.png | 配对页 |
| 06_settings.png | 设置页（含三语切换） |
| 07_home_en_day.png | 首页英文版 |
| 08_world_en_day.png | 世界页英文版 |
| 09_memories_en.png | 回忆页英文版 |
| 10_home_th.png | 首页泰语版 |
| 11_settings_th.png | 设置页泰语版 |

## 多语言

界面支持中文、英文、泰语。泰语是一带一路沿线的非通用语种（中泰铁路方向），用来满足期末作业对"小语种"的要求；TA 的模拟留言也有对应泰语版本，不是只翻译标题。语言选择写入 `sky_settings` 的 `lang` 字段，重开应用后保持。

## 课程对应

第 10 课 · 本地持久化（shared_preferences）

- `sky_entries`：日期 → 心情、随笔
- `sky_pair`：自己的码、对方的码、配对时间
- `sky_settings`：语言（中文 / 英文 / 泰语）、城市、世界心情开关
- `sky_weather_cache`：城市天气缓存

重开应用数据仍在；三个模型的 `load()` 都做了整体兜底，存档损坏会退回空数据而不是卡在启动页。

第 11 课 · 网络请求与三态

- Open-Meteo 免费接口，无需 Key，8 秒超时，校验状态码
- 缓存优先，加载 / 成功 / 失败三态，失败保留上一次数据并标记来自缓存
- 世界页支持下拉刷新与手动重试

TA 的心情与留言是课程版模拟数据：由对方城市天气和稳定哈希生成，刷新不变。接真实后端时只需替换 `SkyModel.partnerMoodFor` 与 `partnerNoteIndexFor` 的数据来源。

## 运行

```bash
flutter pub get
flutter run
```

Web 预览：`flutter run -d chrome`；打包：`flutter build apk --release`。

## 目录

```
lib/
  l10n/        中英泰文案、模拟留言
  models/      心情记录、城市、天气模型
  services/    Open-Meteo 请求
  state/       SettingsModel / SkyModel / WeatherModel
  pages/       六个页面
  theme/       配色与渐变
  widgets/     天空画布、通用卡片
test/          模型与组件测试
```
