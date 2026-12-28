<p align="center"><img src="docs/icon.png" width="96" alt=""></p>
<h1 align="center">Spinora</h1>
<p align="center">Every revolution counts. 每一圈，都算数。</p>
<p align="center"><img src="docs/preview.png" width="540" alt="左右风扇各自的实时转速、运转状态和累计圈数"></p>

**Spinora** 是用 Swift 写的 Mac 风扇监控应用。两只风扇独立显示，停转时动画也会停。只读转速，不调速，数据保存在本机。

## 使用

适用于搭载双风扇的 Apple Silicon MacBook Pro，需 macOS 14 或以上。

[下载 Mac 版](https://github.com/lanbin/Spinora/releases/latest/download/Spinora-macOS-arm64.zip) · 本地签名，未经 Apple 公证。也可安装 Xcode 命令行工具后在项目目录运行

```sh
./build.sh
open Spinora.app
```

关闭窗口后继续记录，可通过 ⌘Tab、Dock 或菜单栏的风扇图标返回。默认左侧为 F0，右侧为 F1，若与机型不符可点「左右互换」。

每秒读取一次 RPM，按相邻读数的平均转速估算累计圈数。休眠、退出和读数中断期间不计入。扇叶按实际 RPM 旋转，高速时叠加慢速光轨方便辨认。

[MIT License](LICENSE)
