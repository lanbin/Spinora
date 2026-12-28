# Spinora · Summer 2000

Copy this folder, edit `theme.json`, then choose **Theme → Open theme folder…** in Spinora. Select the folder again to refresh it after edits. Keep the folder in place. Spinora stores its path locally and falls back to the default theme if the files become unavailable.

复制这个文件夹，编辑 `theme.json`，在 Spinora 的 **主题 → 载入主题文件夹…** 中选择副本。改完再次选择即可刷新。应用只在本机记住路径，文件夹移走后重启会恢复默认主题。

| Field | Meaning | 说明 |
| --- | --- | --- |
| `version` | Keep at 1 | 固定为 1 |
| `name` | Menu name, 1–64 characters | 菜单显示名称 |
| `background` | PNG cropped to fill 800 × 354 pt | 背景图居中填充，建议 1600 × 708 像素 |
| `offsetY` | Vertical shift in points, −177 to 177 | 背景垂直偏移，向下为正，等比例素材填 0 |
| `left`, `right` | Independent fan artwork | 左右两组独立配置 |
| `x`, `y` | Center from top left, in points | 扇叶中心坐标，左上角为原点，范围 0–800 和 0–354 |
| `diameter` | Size in points, 1–354 | 直径，建议用两倍尺寸的透明正方形素材 |
| `rotor` | Blade PNG | 扇叶图，旋转中心为图片正中 |
| `wake` | Optional high-speed blur PNG | 高速光轨图，不需要可删除这个字段 |

Use plain PNG filenames in this folder, up to 4096 × 4096 px and 24 MiB each. Both fans can reuse the same image. The bottom 96 pt are reserved for live data.

文件名直接写同目录的 PNG 文件名，单张最大 4096 × 4096 像素、24 MiB。两侧可共用素材，底部 96 点保留给实时数据。

Artwork and configuration distributed with Spinora under the MIT license. See LICENSE.

## Dashboard colors / 底栏配色

Add any of these optional fields at the top level of `theme.json`. Colors use six-digit sRGB hex values. Omitted colors use the defaults. The speed multiplier changes the animation only (0.0001–1, default 1).

以下配置放在 `theme.json` 顶层。颜色格式为 `#RRGGBB`，可按需填写。动画倍率只改变画面，不改变转速读数或统计。

```json
{
  "speedScale": 0.008,
  "colors": {
    "background": "#F8EDDC",
    "primary": "#211E20",
    "secondary": "#65574E",
    "total": "#283E88",
    "time": "#211E20",
    "active": "#E94D13",
    "inactive": "#948579",
    "divider": "#CEBFAE"
  }
}
```

| Key | Element | 对应区域 |
| --- | --- | --- |
| background | Panel fill | 底栏背景 |
| primary | Fan names and RPM values | 风扇名称和转速数字 |
| secondary | Captions, status and units | 说明、状态和单位 |
| total | Revolution counters | 累计圈数 |
| time | Monitoring clock | 使用时间 |
| active / inactive | Status dots | 运转和停转指示灯 |
| divider | Vertical rules | 分隔线 |

## Reel speed / 左右转速差

Each side can override the global `speedScale` and add a signed `speedOffsetRPM` (−600 to 600, default 0). These affect only animation. At zero RPM or with no reading, the reel always stops.

在 `left` 或 `right` 中设置 `speedScale` 可覆盖全局倍率，`speedOffsetRPM` 为动画转速偏移（−600 至 600，默认 0）。只影响画面，停转或无读数时始终静止。

```text
visual RPM = max(0, measured RPM × speedScale + speedOffsetRPM)
```

Summer 2000 uses a global scale of 0.008. With both fans at 4,000 RPM, the left reel shows 32 RPM and the right shows 38 RPM. Set both offsets to zero to preserve the measured speed ratio.

例如两只风扇均为 4,000 RPM，倍率为 0.008，左偏移 0、右偏移 6，画面分别为每分钟 32 圈和 38 圈。将两侧偏移都设为 0 即可保留真实转速比例。

## Tape window / 透明窗

The optional `tapeWindow` object clips the two animated tape coils to a rounded rectangle. Each coil shares its spindle’s center, speed, offset and stop state. The foreground stays fixed.

在 `theme.json` 的 `tapeWindow` 中配置透明窗。左右磁带卷与对应齿轴共用圆心、倍率、偏移和启停状态。删除此对象可以关闭窗内动画。

| Field | Meaning | 说明 |
| --- | --- | --- |
| x, y | Window center | 窗口中心，原点在画面左上角 |
| width, height, radius | Window size and corner radius | 窗宽、窗高与圆角，单位为点 |
| tape | Rotating coil PNG | 可替换的磁带卷图，圆心居中 |
| glass | Static transparent overlay | 透明刻度和反光，固定不转 |
| leftDiameter, rightDiameter | Reel diameters in points | 左右卷径，可调整窗内露出的磁带宽度 |

Spinora 1.3.1+ supports this layer. Earlier versions show the static background.
