# Create a theme · 主题二创

A theme is a folder containing `theme.json` and the PNGs it references. Start with your own images or use the two built-in themes as examples.

主题是一个文件夹，里面放一份 `theme.json` 和它引用的 PNG。可以从自己的图片开始，也可以对照两个内置示例。

## Minimal theme · 最小配置

Save this as `theme.json` alongside a background named `Bay.png` and a transparent square named `Rotor.png`. Both images are available in [Classic](../Resources/Classic).

将下面的内容保存为 `theme.json`，在同一目录放入背景图 `Bay.png` 和透明正方形转子图 `Rotor.png`。可直接用 [Classic](../Resources/Classic) 的两张图试跑。

```json
{
  "version": 1,
  "name": "My Theme",
  "background": "Bay.png",
  "offsetY": 6,
  "left":  { "x": 136, "y": 175, "diameter": 212, "rotor": "Rotor.png" },
  "right": { "x": 664, "y": 175, "diameter": 212, "rotor": "Rotor.png" }
}
```

Choose **Theme → Open theme folder…** and select the folder containing `theme.json`. Select it again after edits. Keep the folder in place.

在 **主题 → 载入主题文件夹…** 中选择包含 `theme.json` 的文件夹。编辑后重新选择即可刷新。应用会记住路径，请保留原文件夹。

## Layout · 布局

| Field | English | 中文 |
| --- | --- | --- |
| `version`, `name` | Version 1, name of 1–64 characters | 版本固定为 1，名称 1–64 个字符 |
| `background` | Artwork fills 800 × 354 pt above the 96 pt dashboard | 推荐 1600 × 708 像素，底部另留 96 点显示数据 |
| `offsetY` | Optional vertical shift, −177 to 177 pt | 可选背景偏移，正数向下，等比例图可省略 |
| `left`, `right` | Each rotor spins around its image center | 左右独立设置，可共用同一张转子图 |
| `x`, `y` | Center in points from the top left | 圆心以左上角为原点，横向 0–800，纵向 0–354 |
| `diameter` | Diameter in points, 1–354 | 直径 1–354 点，建议图片边长为直径的两倍 |

Use plain filenames. Keep JSON within 64 KiB and each PNG within 4096 × 4096 px and 24 MiB.

直接填写文件名，不使用子目录或符号链接。配置最大 64 KiB，每张 PNG 最大 4096 × 4096 像素、24 MiB。

## Examples · 示例对照

- **[Classic](../Resources/Classic/theme.json)** · Add an optional `wake` to each rotor for high-speed trails. 在左右转子中加入可选的 `wake` 光轨图层。
- **[Summer 2000](../Resources/Summer2000/theme.json)** · Set `colors` for the dashboard and `tapeWindow` for the rotating tape behind fixed glass. 用 `colors` 设置底栏配色，用 `tapeWindow` 让磁带卷在固定刻度后方转动。

At 4,000 RPM, Summer 2000’s `speedScale` of 0.008 gives 32 visual RPM. The right spindle adds 6 via `speedOffsetRPM` for 38 RPM. Both stop at zero. These settings only affect animation. [Full field reference](../Resources/Summer2000/README.md)

两侧实测均为 4,000 RPM 时，磁带主题按 `speedScale` 的 0.008 倍显示，左轴每分钟转 32 圈，右轴通过 `speedOffsetRPM` 加 6 圈，达到 38 圈。风扇停转时对应轴也停转。动画参数不影响统计。[完整字段说明](../Resources/Summer2000/README.md)
