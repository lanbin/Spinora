# Spinora Classic

Copy this folder, edit `theme.json`, then choose **Theme → Open theme folder…** in Spinora. Select the folder again to refresh it after edits. Keep the folder in place. Spinora stores its path locally and falls back to Classic if the files become unavailable.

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
