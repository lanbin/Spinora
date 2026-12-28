<p align="center"><img src="docs/icon.png" width="88" alt=""></p>
<h1 align="center">Spinora</h1>
<p align="center">实时查看 Mac 双风扇转速、估算累计圈数和监测时长。</p>
<p align="center">
  <a href="README.md">English</a> · <strong>简体中文</strong>
</p>
<p align="center">
  <a href="https://github.com/lanbin/Spinora/releases/latest/download/Spinora-macOS-arm64.zip"><strong>下载 Mac 版 ↓</strong></a> · <a href="https://github.com/lanbin/Spinora/releases">更新记录</a> · <a href="LICENSE">MIT</a>
</p>

<p align="center"><img src="docs/preview.png" width="800" alt="左右两侧分别显示风扇实时转速和累计圈数，中间显示累计使用时间"></p>

## 开始使用

需要 Apple 芯片和 macOS 14 或更高版本。实时监测适配双风扇 MacBook Pro，无风扇机型可使用模拟模式。默认跟随系统，可在 **语言** 中切换简体中文、繁体中文、英语或日语。

解压下载的 ZIP，把 **Spinora.app** 拖到「应用程序」，双击打开。

### 首次打开时提示「Apple 无法验证」？

当前版本仅在本地签名，尚未经过 Apple 公证。请先确认文件来自 [Spinora 发布页](https://github.com/lanbin/Spinora/releases/latest)，且你信任该版本。

1. 在提示框中点「完成」。
2. 打开 **系统设置 → 隐私与安全性**，向下滚动到「安全性」。
3. 找到 Spinora，点 **仍要打开**，按提示验证身份并确认打开。

如果系统提示应用已损坏或检测到恶意软件，请停止操作。[查看 Apple 官方说明](https://support.apple.com/zh-cn/102445)

<details>
<summary>从源码构建</summary>

安装 Xcode 命令行工具后，在项目目录运行以下命令。

```sh
./build.sh
open Spinora.app
```

</details>

## 菜单

- **语言** 可即时切换界面语言。**重置** 可单独清零两只风扇的圈数、累计时间，或同时清零，操作前会提示确认。
- **模拟** 在没有检测到风扇时出现。启动后再次打开菜单，可分别设置左右转速（0–8,000 RPM）。模拟数据仅本次有效，不影响真实记录。

关闭窗口后继续监测。按 **⌘Tab** 切回应用，也可以点击 Dock 或菜单栏图标。按 **⌘Q** 退出。

## 主题二创

应用已内置两个主题，可在「主题」菜单切换。制作自己的主题只需编辑 [`theme.json` 配置](docs/themes.md) 并替换 PNG 图片，无需编译。

| 示例 | 适合参考 | 素材与配置 |
| --- | --- | --- |
| [Classic](Resources/Classic/theme.json) | 扇叶定位、高速光轨 | [下载示例包](https://github.com/lanbin/Spinora/releases/latest/download/Spinora-Theme-Example-Classic.zip) |
| [Summer 2000](Resources/Summer2000/theme.json) | 齿轴转速差、磁带透明窗、底栏配色 | [下载示例包](https://github.com/lanbin/Spinora/releases/latest/download/Spinora-Theme-Example-Summer-2000.zip) |

<p align="center"><img src="docs/summer-2000.png" width="640" alt="Spinora · Summer 2000"></p>

## 统计方式

- **风扇圈数** · 左侧显示 F1，右侧显示 F0。每秒采样一次，根据相邻两次读数的平均转速估算圈数，数字在两次采样之间连续递增。
- **累计使用时间** · 只要能读取至少一只风扇的转速就计时，零转速也算。电脑休眠或退出应用后暂停。
- **数据与隐私** · 统计数据保存在本机。Spinora 只读取风扇转速，不调速。

[SAP 72 字体](Resources/SAP72-NOTICE.txt) 采用 [Apache 2.0 许可](Resources/SAP72-LICENSE.txt)。
