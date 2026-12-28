<p align="center"><img src="docs/icon.png" width="88" alt=""></p>
<h1 align="center">Spinora</h1>
<p align="center">Live fan speeds, estimated revolutions and monitoring time for your Mac.</p>
<p align="center">
  <strong>English</strong> · <a href="README.zh-CN.md">简体中文</a>
</p>
<p align="center">
  <a href="https://github.com/lanbin/Spinora/releases/latest/download/Spinora-macOS-arm64.zip"><strong>Download for Mac ↓</strong></a> · <a href="https://github.com/lanbin/Spinora/releases">Release notes</a> · <a href="LICENSE">MIT</a>
</p>

<p align="center"><img src="docs/preview-en.png" width="800" alt="Spinora showing both fans, their live RPM and estimated turns, with monitoring time in the center"></p>

## Get started

Requires Apple silicon and macOS 14 or later. Live monitoring is designed for dual-fan MacBook Pro models. Fanless Macs can use simulation. Choose **Language** for English, Simplified Chinese, Traditional Chinese or Japanese. The default follows macOS.

Unzip the download and open **Spinora.app**. The app is locally signed and hasn't been notarized by Apple. To build it yourself, install the Xcode Command Line Tools and run these commands from the project folder.

```sh
./build.sh
open Spinora.app
```

Close the window to keep monitoring in the background. Press **⌘Tab** to switch back, or use the Dock or menu bar icon. Press **⌘Q** to quit.

## Menus

- **Language** switches the interface immediately. **Reset** clears both fan totals, monitoring time or both after confirmation.
- **Simulation** appears when no fan is detected. Start it, then reopen the menu to adjust each virtual fan from 0 to 8,000 RPM. Simulated totals stay separate and are discarded on exit.
- **Theme** loads a local folder or exports the starter files. [Download the starter kit](https://github.com/lanbin/Spinora/releases/latest/download/Spinora-Classic.zip) · [Edit theme.json](Resources/Classic/README.md)

### Summer 2000

Choose **Theme → Summer 2000** for the white cassette. The six-tooth reels use 0.8% of actual RPM, plus 6 visual RPM on the right. Both settings are editable. [Download the editable theme](https://github.com/lanbin/Spinora/releases/latest/download/Spinora-Summer-2000.zip).

<p align="center"><img src="docs/summer-2000.png" width="640" alt="Spinora · Summer 2000"></p>

## How it counts

- **Fans** · F1 appears on the left and F0 on the right. The display counts up between samples. Spinora reads RPM once a second and estimates revolutions from the average of consecutive readings.
- **Time** · The center clock counts time with valid readings from at least one fan, including zero RPM. The clock pauses when your Mac sleeps or you quit Spinora.
- **Privacy** · Totals stay on your Mac. Spinora only reads fan speeds and never adjusts them.

[SAP 72](Resources/SAP72-NOTICE.txt) is distributed under [Apache 2.0](Resources/SAP72-LICENSE.txt).
