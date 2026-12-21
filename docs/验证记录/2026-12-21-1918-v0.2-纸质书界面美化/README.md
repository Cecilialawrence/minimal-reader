# 2026-12-21 · v0.2 极简纸质书界面美化 + 全局护眼模式

## 目标

1. 按用户确定的视觉方向落地「素纸 · 墨韵」极简纸质书风格，并保留全局及阅读页护眼模式（纸书 / 护眼 / 深色三套主题持久化切换）；
2. 落地 AC-35「TXT 文字封面」（32 开比例 + 书脊色条 + 内框线 + 单字书衣 + 8 组传统低饱和书衣色板按书名哈希），统一书库纸卡、标签胶囊、阅读页极淡书眉/页脚、弹窗拖拽条与纸色预览圆点；
3. 在 **Android 14（API 34）** 独立模拟器上完成纸书/护眼双外观与阅读页实机截屏验收。

## 命令与原始输出

- `flutter analyze` → **exit 0**，0 issues（详见 `flutter-analyze.txt`）
- `flutter test --concurrency=1` → **exit 0**，**145/145 通过**（较上一轮 144 新增全局外观切换持久化测试；详见 `flutter-test.txt`）
- `flutter build apk --debug` → **exit 0**（27.6s），产物 `build/app/outputs/flutter-apk/app-debug.apk`
- `adb -s emulator-5556 install -r -d ...` → `Performing Streamed Install` / `Success`

## 设备与样本（严格非成人向）

- 模拟器：`emulator-5556`（`sdk_phone64_x86_64`，**API 34 / Android 14**，1080×2400），独立端口 5556，验收后已 `emu kill` 关闭。
- 样本：3 本非成人向合成样本（`shanhai` / `qingyun` / `canghai_big5`）。

## 结论

| 验证项 | 结果 | 截图 |
|---|---|---|
| 纸书主题 · 书库页（AC-35 文字封面 + 纸卡 + 标签胶囊 + 待确认） | ✅ 宣纸底 `#F8F5EF` + 细描边纸卡 + 书脊文字封面 + 柔和标签胶囊 | `01-library-paper-theme-API34.png` |
| 纸书主题 · 阅读页（淡墨书眉 + 页脚进度 + 宣纸底） | ✅ 顶部显示当前章名、底部左章右百分比，不干扰正文分页测量 | `02-reader-paper-header-footer-API34.png` |
| 纸书主题 · 设置页（外观主题切换卡 + 分组纸卡） | ✅ 顶部「外观主题」三色圆点卡片清晰，各区块纸卡层次分明 | `03-settings-paper-theme-API34.png` |
| 护眼主题 · 设置页 | ✅ 一键切换温润羊皮纸 `#EFE6D2` + 竹青护眼绿按钮与开关 | `04-settings-eyecare-theme-API34.png` |
| 护眼主题 · 书库页 | ✅ 全局书库无缝切换护眼米黄纸面与竹青绿标签胶囊 | `05-library-eyecare-theme-API34.png` |

## 由此产生的修复

- **文字封面首字精简**：首版 `BookCover` 展示 2 个字，导致测试中两字书名（如 `书甲`）在封面与标题处各命中一次 `find.text`；改为传统书衣单字排版（居中 16sp 墨字）后既更克制耐看，也 100% 兼容原有回归测试。
