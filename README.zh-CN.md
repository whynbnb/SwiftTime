<p align="center">
  <img src="Resources/Assets.xcassets/AppIcon.appiconset/icon_512x512@2x.png" width="120" alt="SwiftTime 应用图标">
</p>

<h1 align="center">SwiftTime</h1>

<p align="center">在 macOS 上看见你的人生年与周。</p>

<p align="center"><a href="README.md">English</a> · <b>简体中文</b></p>

> Vibe Coding而成（DeepSeek V4.1 Flash 1214 / OpenCode / HITL）

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/whynbnb/SwiftTime" alt="MIT 开源协议"></a>
  <img src="https://img.shields.io/badge/macOS-15%2B-black?logo=apple" alt="macOS 15+">
  <img src="https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white" alt="Swift 6">
  <img src="https://img.shields.io/badge/SwiftUI-0A84FF" alt="SwiftUI">
</p>

## 截图

| 总览 | 人生年表 |
|:---:|:---:|
| ![总览](docs/screenshots/overview-zh.png) | ![人生年表](docs/screenshots/years-zh.png) |
| **人生周表** | **里程碑** |
| ![人生周表](docs/screenshots/weeks-zh.png) | ![里程碑](docs/screenshots/milestones-zh.png) |
| **万年历** | **字符日历** |
| ![万年历](docs/screenshots/forebruary-zh.png) | ![字符日历](docs/screenshots/text-calendar-zh.png) |
| **字符时钟** | **时间异闻** |
| ![字符时钟](docs/screenshots/text-clock-zh.png) | ![时间异闻](docs/screenshots/curiosities-zh.png) |

| 日期彩蛋 |
|:---:|
| ![日期彩蛋](docs/screenshots/date-radar-zh.png) |

## 功能

- 年 / 月 / 周 / 日进度一览
- **人生**标签页内含**人生年表**与**人生周表**子视图，悬停格子会高亮并显示对应日期
- 可选中国古代年龄称谓着色（三十而立 … 百岁期颐），图例按预期寿命过滤
- **里程碑**：一生只发生一次的稀有节点（第 1,000 至 40,000 天、10 亿秒、50 万小时、第 500 / 1,000 个月、黄金生日、第 100 次满月），并倒数下一个节点；附**人生换算机**（看过的满月、火星 / 水星年龄、估算心跳、呼吸与睡眠）
- **Forebruary** 风格万年历：月份窗口自由拖动，松手校准到最近的月份；实时识别月份；同一位置的多个月份以可点击标签列出；支持年 / 月直接切换
- **字符日历**：九种样式的可复制纯文本日历（双线、单线、圆角、粗线、简约、ASCII、打字机、带圈数字、无衬线），支持日 / 月 / 年调整、日期信息（单行 / 多行）与 Markdown 代码块导出（灵感来自 Namecheap 的 Unicode Calendar Generator）；可切换到**字符时钟**，用同样九种样式实时跳动
- **时间异闻**：实时显示 Unix 时间戳（十进制与十六进制）、儒略日、Swatch 互联网时间、法国十进制时间、玛雅长纪历，以及当前月相与下个满月 / 新月 —— 全部本地计算，不依赖历法数据表
- **日期彩蛋**：倒数下一个 13 号星期五、回文日期、年月日同尾日、月日同数日、平方日与闰日，以及**Doomsday 心算台**（分步演示康威算法并列出当年各月锚点日）
- 另类时钟、月相、稀有里程碑、规律日期与 Doomsday 推算全部在本地用闭式公式计算，不依赖网络、历法数据表或长期维护的数据
- 语言：跟随系统 / 中文 / English；主题：跟随系统 / 浅色 / 深色；一周可从周日或周一开始
- 记住上次所在的标签页与人生子视图、万年历的年份 / 月份 / 窗口位置，以及字符日历的模式、日期、样式与选项

## 构建

用 Xcode 打开，选择 `SwiftTime` scheme 运行：

```bash
open SwiftTime.xcodeproj
```

或在命令行构建（工程由 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 根据 `project.yml` 生成）：

```bash
brew install xcodegen   # 仅首次
xcodegen generate
xcodebuild -project SwiftTime.xcodeproj -scheme SwiftTime \
  -destination 'platform=macOS' -configuration Debug build
```

也支持 Swift Package：

```bash
swift build
swift run SwiftTime
```

修改 `project.yml` 后重新执行 `xcodegen generate`。`Sources/` 与 `Resources/` 下的文件会被自动纳入。

## 开源协议

本项目以 [MIT License](LICENSE) 开源，Copyright © 2026 0x574859。

Forebruary 万年历的原创概念来自 Ilya Birman，本项目为独立重新实现，并非原版复刻。

## 目录

| 路径 | 说明 |
|------|------|
| `Sources/` | 应用源码 |
| `Resources/Assets.xcassets` | 应用图标（macOS 标准圆角方形，16–1024 px） |
| `docs/` | README 中使用的截图 |
| `project.yml` | XcodeGen 工程描述，工程配置的唯一来源 |
| `SwiftTime.xcodeproj` | 生成的 Xcode 工程 |
| `SwiftTime.entitlements` | 主应用权限 |
| `LICENSE` | MIT 开源协议 |
