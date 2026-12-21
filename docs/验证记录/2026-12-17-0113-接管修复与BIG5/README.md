# 2026-12-17 · 接管修复 + BIG5 + 懒加载 + Riverpod + API 34 SAF 验证

## 目标

1. 在保留项目于 `E:\minimal-reader`（exFAT）的前提下恢复依赖解析、Git 基线与 `E:\AndroidSDK` 构建链；
2. 修复接管审查发现的全部 P0/P1 核心缺陷（含滚动模式退出归零、标签 `layer` 命名冲突、按章 seek 懒加载、空文件入库、原地修改重复建书、分页性能与 `SafeArea` 嵌套、双锚点标题恢复、BIG5 编码与手动切换等）；
3. 补齐 2026-12-15 遗漏的随机挑一本/搜索/移出书库归档，并首次在 **Android 14（API 34）** 独立模拟器上验证 SAF 分区存储。

## 命令与原始输出

- `flutter analyze` → **exit 0**，0 issues（详见 `flutter-analyze.txt`）
- `flutter test --concurrency=1` → **exit 0**，**114/114 通过**（详见 `flutter-test.txt`）
- `dart run tool/verify_core.dart scripts/experiment0/books` → 编码不确定 **0/26**（`utf-8: 20, gb18030: 3, utf-8-sig: 3`，降级 4/26，平均 699ms/本）
- `flutter build apk --debug` → **exit 0**，产物 `build/app/outputs/flutter-apk/app-debug.apk`
- `adb -s emulator-5556 install -r -d ...` → `Performing Streamed Install` / `Success`
- `logcat -d -s AndroidRuntime:E flutter:E` → **空（0 错误）**

## 设备与样本（严格非成人向）

- 模拟器：`emulator-5556`（`sdk_phone64_x86_64`，`Android SDK built for x86_64`，**API 34 / Android 14**，1080×2400），独立端口 5556，未触碰 `5554`。
- 样本目录：`/sdcard/Download/MRBooks/`（Android 14 SAF 禁止直接授权根目录 `/sdcard` 与 `Download`，子目录可正常授权）：
  - `qingyun.txt`：UTF-8 BOM + 2 行水印 + 连续空行 + CRLF（6 章，正文含“孙尚香”）
  - `shanhai.txt`：GB18030（5 章）
  - `canghai_big5.txt`：BIG5 繁体（4 章）
  - `empty_test.txt`：0 字节空文件

## 结论

| 验证项 | 规模 | 结果 |
|---|---|---|
| 冷启动空书库（API 34） | — | ✅ 无崩溃，`随机挑一本` 禁用（`01-空书库-API34.png`） |
| Android 14 SAF 授权 + 导入 | 4 文件（3 有效 + 1 空） | ✅ `新增 3 本 · 失败 1 本`；`gb18030` / `utf-8-sig` / `big5` 全部准确识别，空文件被拦截（`02-SAF导入结果-API34.png`） |
| BIG5 按章 `readRange` 懒加载阅读 | 1 本（4 章） | ✅ 繁体正文无乱码（`03-BIG5懒加载阅读-API34.png`） |
| 阅读设置与手动编码切换 | — | ✅ 面板显示翻页方式与 6 种编码，当前选中 `BIG5 (繁体)`（`04-设置面板与编码切换-API34.png`） |
| 切滚动模式正常返回 + 继续阅读 | — | ✅ 返回后顶部显示 `继续阅读 · canghai_big5`，列表显示 `第 1/4 章`（`05-继续阅读与进度-API34.png`） |
| BOM + 水印 + CRLF 书目录跳转 seek | 1 本跳第 3 章 | ✅ 直接命中 `第3章 青山剑起3`，无乱码/漂移/水印，保留“孙尚香”（`06-BOM书第3章seek验证-API34.png`） |
| 筛选面板（词表 v1.4 分组 + 未归类） | 60 词条 | ✅ 顶部含 `仅看未归类`，标签按大类/题材/流派结构/感情线分组（`07-筛选面板-词表v1.4与未归类-API34.png`） |
| 持久授权增量复扫 | 4 文件 | ✅ 点「扫描上次的」返回 `未变化 3 本 · 失败 1 本` |
| 滚动退出不归零 / v2→v3 迁移 / 空文件 / 双锚点 | 自动化回归 | ✅ 均由新增单测/widget 测试覆盖（114/114） |

## 由此产生的修复

- **迁移测试抓出的真 Bug**：`database.dart` 的 `_migrateTagLayers()` 在合并同名中文/英文 `layer` 标签时，因 `onUpgrade` 阶段 `PRAGMA foreign_keys` 尚未开启，`DELETE FROM tags` 不会级联删除旧 `book_tags` 行。已改为先显式执行 `DELETE FROM book_tags WHERE tag_id = ?`。
- **PowerShell 5.1 兼容性**：`scripts/archive_verify.ps1` 原为无 BOM UTF-8 含中文注释，在 Windows PowerShell 5.1 下报语法错；已改为纯 ASCII 字符构造中文路径，同时兼容 PS 5.1 与 pwsh 7+。

## 未覆盖项

- 300 本批量导入耗时（AC-01）、50MB 单文件实测（AC-04）、1000 本筛选耗时（AC-17）、30 分钟连续阅读内存（AC-29）尚未进行规模压测。
