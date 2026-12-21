# 2026-12-21 · v0.2 跨章自动滑动翻页 + 打标队列续跑与进度条修复

## 目标

1. 修复阅读页体验问题：分页模式（左右翻页）与滚动模式（上下滚动）在横屏/竖屏下均支持章末继续滑自动进入下一章开头、章首回滑自动进入上一章末尾，移除滚动模式底部强制手动切章按钮；
2. 修复打标队列卡在「待处理」与缺少直观进度条反馈的问题：已有 `pending` 任务时再次触发打标或点击「继续打标」可立即启动、透出实时处理书名与错误原因、在设置页与书库顶部展示清晰的动态/百分比进度条；
3. 通过本机模拟 OpenAI HTTP 服务在 **Android 14（API 34）** 独立模拟器上完整走通「一键打标 → 实时进度条 → 3 本书落库 → 待确认页」端到端闭环。

## 命令与原始输出

- `flutter analyze` → **exit 0**，0 issues（详见 `flutter-analyze.txt`）
- `flutter test --concurrency=1` → **exit 0**，**144/144 通过**（较上一轮 140 新增 4 条回归测试；详见 `flutter-test.txt`）
- `flutter build apk --debug` → **exit 0**（48.2s），产物 `build/app/outputs/flutter-apk/app-debug.apk`
- `adb -s emulator-5556 install -r -d ...` → `Performing Streamed Install` / `Success`
- `logcat -d -s AndroidRuntime:E flutter:E` → `minimal_reader` 与 `flutter` **0 错误**（仅 AOSP 系统自带 `com.android.quicksearchbox` 报错，与应用无关）

## 设备与样本（严格非成人向）

- 模拟器：`emulator-5556`（`sdk_phone64_x86_64`，**API 34 / Android 14**，1080×2400），独立端口 5556，验收后已 `emu kill` 关闭。
- 样本：3 本非成人向合成样本（`shanhai` / `qingyun` / `canghai_big5`）；通过 `adb -s emulator-5556 reverse tcp:18765 tcp:18765` 连接本机临时模拟 OpenAI 服务（`shanhai` 返回置信度 `0.45`，其余 `0.88`）。

## 结论

| 验证项 | 规模 | 结果 |
|---|---|---|
| 滚动模式章末上滑自动进下一章 | 第 2 章 → 第 3 章 | ✅ 章末提示 `第 2/6 章 · 继续上滑进入下一章`（`01-scroll-ch2-bottom-API34.png`），上滑自动进入 `第3章 青山剑起3` 开头（`02-scroll-swipe-to-ch3-top-API34.png`） |
| 滚动模式章首下拉自动回上一章末尾 | 第 3 章 → 第 2 章末 | ✅ 下拉自动跳回第 2 章底部（`03-scroll-swipe-back-ch2-end-API34.png`） |
| 分页模式章末左滑/章首右滑跨章 | 3 章测试书 | ✅ 自动化 widget 回归测试通过（`test/reader_page_test.dart`） |
| 设置页实时打标进度条（0% → 67%） | 3 本并发 | ✅ 启动后立即显示动态进度条、`进行中 3` 与当前处理书名《canghai_big5》（`04-tagging-progress-0pct-API34.png`）；推进至 `2/3（67%）· 正在处理《shanhai》`（`05-tagging-progress-67pct-API34.png`） |
| 书库落库与待确认页闭环 | 3 本（1 本低置信度） | ✅ 书库 3 本全部显示 AI 标签且顶部出现 `待确认 1`（`06-library-tagged-pending-API34.png`）；点击进入待确认页展示 `置信度 45%`、AI 依据、`改标`/`确认保留`（`07-pending-review-page-API34.png`） |

## 由此产生的修复

- **阅读页**：`ReaderPage` 的 `PageView` 与 `SingleChildScrollView` 均启用 `AlwaysScrollableScrollPhysics` 并接入统一边缘越界滑动检测（同时兼容 `ClampingScrollPhysics` 与 `BouncingScrollPhysics`），预取前后相邻两章，并在滚动恢复完成前屏蔽误触与错误保存。
- **打标队列**：`SettingsPage._tagUntagged` 在 `added == 0` 但 `snap.pending > 0` 时仍调用 `worker.start()`；新增「继续打标（N）」按钮与设置页/书库顶部动态进度条；`TagQueueWorker` 补齐 `currentBookTitle`、`_claimChain` 错误恢复以及 `providerFactory` 为空/异常时的 `lastError` 透出。
- **BlueStacks / 残缺 Keymaster HAL 兼容（`19af109`）**：用户实机测试暴露模拟器 `AndroidKeyStore` 加密后解密抛 `GeneralSecurityException` 导致密钥被误删；`AndroidSecretStore.kt` 增加写入往返解密自检与 `MODE_PRIVATE` 本地 256-bit AES-GCM 降级（`ks:` / `sw:` + `commit()`），`tagProviderFactoryProvider` 优先复用已保存内存配置。用户复测后确认基本功能正常。

## 未覆盖项

- 300 本批量导入耗时（AC-01）、50MB 单文件实测（AC-04）、1000 本筛选耗时（AC-17）与 30 分钟连续阅读内存（AC-29）仍待规模压测。
