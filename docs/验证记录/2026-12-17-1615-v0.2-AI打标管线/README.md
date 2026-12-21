# 2026-12-17 · v0.2 AI 自动打标管线（F6/F7/F13/待确认）

## 目标

1. 落地 v0.2 核心：受控词表 v1.4 完整解析、数据库 schema v4（打标元数据与 `idx_books_tag_review_pending` 索引）、纯 Dart AI 打标引擎（`lib/core/tagging/`，0 Flutter/平台依赖）、原生 `AndroidKeyStore` AES-256-GCM 密钥存储桥接与 `INTERNET` 权限；
2. 补齐 F6 特征词**每万字密度 + 停用组合**统计、F7 异步限流/退避/断点续跑队列与 `manual > site > llm` 合并保护、F13 设置页（API Key / Base URL / 模型 / 测试连接 / 队列控制 / 受控词表 v1.4 只读查看）与低置信度「待确认」页面；
3. 验证 `core/` 纯 Dart 分层、全量离线单测与组件测试、Android debug APK 构建，并在 **Android 14（API 34）** 独立模拟器上实测 **v3 → v4 真机无损升级**、`AndroidKeyStore` 加密落盘与强杀重启恢复、词表只读查看与无 Key 降级（AC-28）。

## 命令与原始输出

- `core/` 反向依赖扫描（`flutter` / `material_ui` / `platform/` / `features/`）→ **0 命中**
- `dart run build_runner build` → **exit 0**（20s AOT，55 outputs，**0 告警**；已通过 `@ReferenceName('canonicalDuplicateLinks')` 消除原有 `duplicateLinksRefs` 提示）
- `flutter analyze` → **exit 0**，0 issues（详见 `flutter-analyze.txt`）
- `flutter test --concurrency=1` → **exit 0**，**140/140 通过**（17 个测试文件，较上一轮 114 新增 26 条；详见 `flutter-test.txt`）
- `flutter build apk --debug` → **exit 0**（43.4s），产物 `build/app/outputs/flutter-apk/app-debug.apk`（`202,042,960` 字节，约 192.7 MB）
- `adb -s emulator-5556 install -r -d ...` → `Performing Streamed Install` / `Success`
- `adb -s emulator-5556 shell dumpsys package dev.minimalreader.minimal_reader | Select-String 'INTERNET'` → `android.permission.INTERNET: granted=true`
- `run-as ... cat shared_prefs/minimal_reader_secrets.xml`（保存临时测试 Key 后）→ 仅含 Base64 密文（首字节 `0x0C` 为 12 字节 GCM IV 长度），**不含明文**；点「清除 Key」后恢复 `<map />`
- `run-as ... grep -a -c` 检索 `app_flutter/minimal_reader.sqlite` → 临时测试 Key 命中 **0**、`tagging.apiKey` 键名命中 **0**
- `adb -s emulator-5556 logcat -d -s AndroidRuntime:E flutter:E` → **空（0 错误）**；`logcat` 检索临时测试 Key 命中 **0**

## 设备与样本（严格非成人向）

- 模拟器：`emulator-5556`（`sdk_phone64_x86_64`，`Android SDK built for x86_64`，**API 34 / Android 14**，1080×2400），独立端口 5556，未触碰在线的 `emulator-5554`（`SM_G998B`）；验收后已通过 `adb -s emulator-5556 emu kill` 关闭。
- 复用上一轮已导入的 3 本非成人向合成样本（`shanhai` / `qingyun` / `canghai_big5`）与 `/sdcard/Download/MRBooks/`（含 0 字节 `empty_test.txt`）。

## 结论

| 验证项 | 规模 | 结果 |
|---|---|---|
| schema v3 → v4 真机无损升级 | 3 本 + 阅读进度 | ✅ 覆盖安装直接启动，3 本书与 `继续阅读 · qingyun（第 3/6 章）` 完整保留，无进度条干扰（`01-library-v3-to-v4-API34.png`） |
| 设置页初始态 | — | ✅ 展示密文 API Key 输入框、默认 DeepSeek Base URL/模型、导入后自动打标开关、队列统计（`02-settings-initial-API34.png`） |
| `AndroidKeyStore` 加密落盘 | 1 个临时测试 Key | ✅ 保存后输入框圆点遮罩、`清除 Key` 出现（`03-settings-apikey-saved-API34.png`）；xml 仅存 Base64 密文；SQLite 与 `logcat` 均 0 明文命中 |
| 强杀重启 Keystore 恢复 | `am force-stop` | ✅ 冷重启再进设置页，Key 成功解密回填且保持遮罩（`04-settings-keystore-reopen-API34.png`） |
| 清除 Key 与词表入口 | — | ✅ 提示「仅使用手动打标」，xml 清空为 `<map />`，底部显示 `受控词表 v1.4（共 60 项）`（`05-settings-cleared-and-vocab-API34.png`） |
| 受控词表 v1.4 只读查看 | 60 词条 | ✅ 展示版本说明、每书上限与展开的 `大类（11）`（`06-vocab-v1.4-readonly-API34.png`） |
| 无 Key 降级增量复扫（AC-28） | 4 文件（3 有效 + 1 空） | ✅ 返回 `未变化 3 本 · 失败 1 本`，无报错或阻断弹窗（`07-nokey-rescan-degrade-API34.png`） |
| 筛选面板「仅看待确认」 | 60 词条 | ✅ 顶部双 Chip（`仅看未归类` / `仅看待确认`）无溢出，分组标签正常（`08-filter-pending-review-API34.png`） |
| 离线引擎与迁移回归 | 140 用例（+26） | ✅ 密度/停用组合/3M 上限、Prompt 防二次替换、编号归一化/OOV/层级/`romance` 互斥/成人跳过、429 退避、401 脱敏与暂停、并发 ≤ 3、`recoverInterrupted`、`manual > site > llm`、>1MB 懒采样、v2→v4 与 v3→v4 迁移、设置页/待确认页/进度条/TagSheet 依据均全绿 |

## 由此产生的修复

- **跨版本升级建索引顺序隐患**：在 `database.dart` `onUpgrade` 中，原 `from < 3` 分支直接调用 `_createIndexes()`；若升级至 v4 时从 v2 跨版本迁移，`_createIndexes()` 包含 `idx_books_tag_review_pending` 会在新增该列前执行导致崩溃。已改为在所有 `if (from < ...)` 新增列逻辑完成后统一调用一次 `_createIndexes()`，并由 `test/database_test.dart` 的 v2→v4 测试验证。
- **片段识别正则边界 Bug**：首轮测试中 `TextSampler.isLikelyFragment('sample_ch03', 50000)` 返回 `false`，原因是 `\b` 将 `_` 视为词字符。已改为 `(?<![a-zA-Z0-9])ch(?:apter)?[\s._-]*\d+(?![a-zA-Z0-9])`。
- **无 `PUB_HOSTED_URL` 环境变量时 `dart run build_runner` 阻塞**：未设置国内镜像时 `dart run` 挂起；在调用前显式设置 `PUB_HOSTED_URL` 与 `FLUTTER_STORAGE_BASE_URL` 后 33s 完成。

## 未覆盖项

- **真实 DeepSeek API 端到端联调**（AC-08 / AC-12 / AC-13）：本次未配置真实付费 Key，所有 HTTP 交互均由注入的离线 `TagHttpPost` 与 `_FakeTagProvider` 验证；待用户在设置页填入真实 Key 后再做实网抽检（建议先测 3~5 本非成人向书）。
- 300 本批量导入耗时（AC-01）、50MB 单文件实测（AC-04）、1000 本筛选耗时（AC-17）、30 分钟连续阅读内存（AC-29）仍待后续规模压测。
