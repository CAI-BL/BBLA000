# 铁馆健身 · iOS 自用训练记录 App

仿你给的两张截图做的原生 SwiftUI App：深墨绿玻璃拟态 + 能量环打卡 + 器械线稿动作图 + 训练记录 + 体重体脂曲线 + 训练提醒。
全部数据存本机 JSON，不联网、不要服务器、不要账号。

---

## 一、先把「IPA 和巨魔」这件事说清楚

> **本项目已按 iOS 18 / iPhone 14 及以上调整**：最低系统 `18.0`，只支持 arm64 竖屏。
>
> **⚠️ 巨魔装不了 iOS 18。** TrollStore 依赖 CoreTrust 漏洞，只覆盖 iOS 14.0–16.6.1（少数机型 17.0）。系统是 18 的话，IPA 要换签名方式：免费 Apple ID（7 天重签，需电脑）、付费开发者账号（1 年）、或 ESign / Feather 这类自签工具。

**巨魔（TrollStore）不需要续签。** 它利用的是系统 CoreTrust 漏洞，装上就是永久签名，重启、断电都还在，不存在 7 天掉签名的问题。所以你真正需要的是一个 **未签名（unsigned）的 IPA**，不能是个人证书/企业证书签过的包——签过的反而可能装不上。

**IPA 必须由 macOS 上的 Xcode 编译。** 我这边是 Linux 云主机，没有 Xcode、没有 iOS SDK（试过 xtool，它要一份官方 `Xcode.xip`，需 Apple ID 登录 + 7~10GB 空间，这台机器都满足不了），所以我没法直接把二进制 IPA 递到你手里。

下面三条路，任选一条，都能拿到 `TieGuan-unsigned.ipa`（方案 A 同时支持 iOS 18 自签安装）：

| 方案 | 需要什么 | 耗时 | 适合谁 |
|---|---|---|---|
| **A. GitHub Actions 云端打包（推荐）** | 一个 GitHub 账号（免费），不用 Mac、不用 Apple ID | 约 8 分钟 | 你现在的情况 |
| B. Mac 本地打包 | 一台 Mac + Xcode | 约 5 分钟 | 有 Mac 的人 |
| C. Windows/Linux + xtool | 官方 Xcode.xip（Apple ID 下载） | 约 1 小时折腾 | 想长期在 Windows 上开发 |

---

## 二、方案 A：GitHub Actions 出 IPA（不用 Mac）

### 1. 建仓库并上传代码

1. 打开 github.com，右上角 `+` → **New repository**，名字随便（如 `tieugan-ios`），选 **Private** 也行，**不要**勾选 README/gitignore（保持空仓库）。
2. 在新仓库页面点 **uploading an existing file**，把本文件夹里的这些内容拖进去（注意 `.github` 是隐藏目录，要在文件管理器里开启「显示隐藏文件」再拖，或者用下面的 git 命令）：

```bash
cd TieGuanApp
git init
git add -A
git commit -m "feat: 铁馆健身 iOS App"
git branch -M main
git remote add origin https://github.com/你的用户名/tieugan-ios.git
git push -u origin main
```

> 网页拖拽也行，但 `.github/workflows/build-ipa.yml` 一定要传上去，否则没有流水线。

### 2. 跑流水线

1. 进仓库 → 顶部 **Actions** 标签。
2. 第一次会提示启用，点 **I understand my workflows, go ahead and enable them**。
3. 左侧选 **Build-unsigned-IPA** → 右边 **Run workflow** → 分支选 `main` → 绿色 **Run workflow**。
4. 等 6~10 分钟（第一次要装 XcodeGen，会慢一点）。黄色圆点变绿勾就好了。

### 3. 下载 IPA

1. 点进这次运行记录 → 页面底部 **Artifacts** → 下载 `TieGuan-unsigned-ipa`。
2. 得到的是一个 `.zip`，解压后里面就是 **`TieGuan-unsigned.ipa`**。

### 4. 传到手机并安装

1. 把 `TieGuan-unsigned.ipa` 传到 iPhone：AirDrop / 微信「文件传输助手」发给自己 / iCloud 云盘 / 数据线都行。用微信传的记得在「文件」里**用其他应用打开 → 存储到"文件"**。
2. 打开 **TrollStore（巨魔）** → 右下角 **+** → 选 **Install IPA File** → 从「文件」里挑刚存的 ipa。
3. 装完桌面出现「铁馆健身」，点开即可。

> 巨魔装完就是永久的，别再去点"续签"，也不用 AltStore/Sideloadly 那套 7 天重签。

---

## 三、方案 B：Mac 本地打包

```bash
brew install xcodegen
cd TieGuanApp
chmod +x build.sh
./build.sh
```

最后一行会打印 IPA 路径。想用 Xcode 打开调 UI：先 `xcodegen generate`，再 `open TieGuan.xcodeproj`。

---

## 四、方案 C：Windows / Linux 用 xtool

前提是你自己用 Apple ID 在 developer.apple.com 下到 `Xcode.xip`（约 7~10GB）。

1. 装 Swift 6.x（swift.org 的 Windows/Linux 版）+ xtool（GitHub Releases 的 AppImage / exe）。
2. `xtool setup` → 输入 `Xcode.xip` 路径，它会抽出 Darwin SDK。
3. 用 SwiftPM 结构组织，`xtool dev build`，产物在 `.build/`，再自己打成 `Payload/xxx.app` + zip 成 ipa。

这条路坑最多（SDK 抽取慢、内存要 8G+、通知/图表某些 API 需要确认），除非你想长期在 Windows 写 iOS，否则建议直接走方案 A。

---

## 五、巨魔安装常见坑

| 现象 | 原因 / 解决 |
|---|---|
| 提示 "The app is signed" / 装不上 | 包里带了签名。用本仓库流水线出的是纯未签名包；若自己打过包，删掉 `Payload/xxx.app/_CodeSignature` 和 `embedded.mobileprovision` 再 zip。 |
| 巨魔装不了，闪退 | 巨魔只支持 iOS 14.0 ~ 16.6.1（部分机型 17.0）。**iOS 18 用不了巨魔**，改用免费 Apple ID / 付费证书 / ESign 自签，IPA 本身不变。 |
| 桌面图标是白的 | 图标未编译进 `Assets.car`。用流水线出的包不会；自己改过项目的话确认 `ASSETCATALOG_COMPILER_APPICON_NAME=AppIcon`。 |
| 打开后没有训练提醒 | 首次要让系统弹通知授权：设置页 → 打开「训练提醒」→ 允许通知；或去 iOS 设置 → 通知 → 铁馆健身 → 允许。 |
| 装完打不开、秒退 | 多半是架构或 iOS 版本不匹配（本项目最低 iOS 18.0，仅 iPhone 14 及以上）。 |

---

## 六、App 里有什么

**四个 Tab（完全照你的截图）**

1. **到店记录**：能量环（本周打卡 3/4 天）、连续打卡 / 连胜火焰、体脂率近 7 日变化、本周打卡七个圆点、训练内容记录汇总、器械图鉴入口。
2. **训练记录**：训练日志 / 统计分析切换；「记有氧爬坡」「记力量器械」两张渐变大卡；本周记录 / 有氧时长 / 力量组数；筛选（全部 / 有氧 / 胸 / 背 / 腿臀 / 肩 / 手臂）；按天分组的记录卡片，每条带器械线稿图、部位标签、坡度速度时长或重量×次数×组数、总容量、估算 1RM、心率、点评。点开是详情，可删除。
3. **身体变化**：最新体重 / 体脂、体重趋势折线（带渐变面积）、体脂趋势、历史记录、录入入口。
4. **设置**：训练提醒（开关 + 时间 + 星期几）、每周到店天数目标、每周有氧目标、通知授权、恢复示例数据、清空数据。

**动作示意图**：12 张深色圆角底 + 浅色线稿的器械动作图（跑步机爬坡、椭圆机、哑铃飞鸟、史密斯卧推、坐姿推胸机、蝴蝶机夹胸、高位下拉、坐姿划船、哈克深蹲、腿举、坐姿腿屈伸、哑铃侧平举），已编进 Assets。

**计算逻辑**

- 有氧累计爬升 = 时长(h) × 速度(km/h) × 1000 × 坡度%
- 有氧热量 ≈ 时长 × (速度×1.1 + 坡度×0.55 + 4.2)
- 力量总容量 = 最重 × (组数 × 次数)
- 估算 1RM = 重量 × (1 + 次数/30)（Epley 公式）

---

## 七、想改的话，改这几个地方

| 想改什么 | 文件 |
|---|---|
| 主色、渐变、圆角 | `TieGuan/Theme/Theme.swift` |
| 首页卡片布局与文案 | `TieGuan/Views/HomeView.swift` |
| 训练列表 / 筛选 / 统计图 | `TieGuan/Views/RecordsView.swift` |
| 器械动作库（增删动作、要点、默认重量） | `TieGuan/Models/Models.swift` 里的 `ExerciseLibrary` |
| 提醒文案、提醒逻辑 | `TieGuan/Store/ReminderManager.swift` |
| 示例数据 / 存储路径 / 统计口径 | `TieGuan/Store/AppStore.swift` |
| 包名、版本号、最低系统 | `project.yml` + `Info.plist` |

动作示意图：把新图（正方形、深色底最佳）1206×1206 或 600×600 放进 `TieGuan/Resources/Assets.xcassets/`，新建 `xxx.imageset`，再在 `ExerciseLibrary` 里把 `icon` 写成 `xxx` 即可。

---

## 八、数据与隐私

- 存储位置：App 沙盒 `Documents/tieguan-data.json`，单文件 JSON。
- 不联网、不上传、不需要登录。删 App 即清空数据；换机可用「文件」App 备份这个 json。
- 首次启动会写入一批示例数据（就是你截图里 12月9日 那几条），设置页可「清空所有记录」或「恢复示例数据」。

---

## 九、目录结构

```
TieGuanApp/
├─ project.yml                  # XcodeGen 工程描述（不手写 pbxproj）
├─ Info.plist                   # 显示名「铁馆健身」、竖屏、深色、最低 iOS 16
├─ build.sh                     # Mac 一键出未签名 IPA
├─ .github/workflows/build-ipa.yml  # GitHub Actions 云端出 IPA
├─ .gitignore
└─ TieGuan/
   ├─ App/TieGuanApp.swift
   ├─ Models/Models.swift
   ├─ Store/AppStore.swift
   ├─ Store/ReminderManager.swift
   ├─ Theme/Theme.swift
   ├─ Components/Components.swift
   ├─ Views/RootTabView.swift
   ├─ Views/HomeView.swift
   ├─ Views/RecordsView.swift
   ├─ Views/BodyView.swift
   ├─ Views/SettingsView.swift
   ├─ Views/ExerciseLibraryView.swift
   ├─ Views/Sheets/AddCardioSheet.swift
   ├─ Views/Sheets/AddStrengthSheet.swift
   └─ Resources/Assets.xcassets   # AppIcon + 12 张动作线稿
```
