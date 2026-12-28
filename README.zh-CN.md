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

下载解压后打开 **Spinora.app**。应用仅在本地签名，未经 Apple 公证。如需自行构建，请安装 Xcode 命令行工具，在项目目录运行以下命令。

```sh
./build.sh
open Spinora.app
```

关闭窗口后继续监测。按 **⌘Tab** 切回应用，也可以点击 Dock 或菜单栏图标。按 **⌘Q** 退出。

## 菜单

- **语言** 可即时切换界面语言。**重置** 可单独清零两只风扇的圈数、累计时间，或同时清零，操作前会提示确认。
- **模拟** 在没有检测到风扇时出现。启动后再次打开菜单，可分别设置左右转速（0–8,000 RPM）。模拟数据仅本次有效，不影响真实记录。
- **主题** 可载入本地文件夹或导出默认素材。[下载素材包](https://github.com/lanbin/Spinora/releases/latest/download/Spinora-Classic.zip) · [查看配置说明](Resources/Classic/README.md)

### Summer 2000

选择 **主题 → Summer 2000** 切换到白色磁带。六齿卷轴按实际转速的 0.8% 播放，右轴动画额外增加 6 RPM，倍率和偏移均可配置。[下载可编辑素材包](https://github.com/lanbin/Spinora/releases/latest/download/Spinora-Summer-2000.zip)。

<p align="center"><img src="docs/summer-2000.png" width="640" alt="Spinora · Summer 2000"></p>

## 统计方式

- **风扇圈数** · 左侧显示 F1，右侧显示 F0。每秒采样一次，根据相邻两次读数的平均转速估算圈数，数字在两次采样之间连续递增。
- **累计使用时间** · 只要能读取至少一只风扇的转速就计时，零转速也算。电脑休眠或退出应用后暂停。
- **数据与隐私** · 统计数据保存在本机。Spinora 只读取风扇转速，不调速。

[SAP 72 字体](Resources/SAP72-NOTICE.txt) 采用 [Apache 2.0 许可](Resources/SAP72-LICENSE.txt)。
