# 2026-11-14 · Android SAF 导入

## 目标

验证「选目录 → 持久授权 → 扫描 → 解码 → 分章 → 入库」在真机上成立，并确认增量扫描不会重复入库。

## 设备与样本

- 模拟器：`emulator-5554`，**API 28**（Android 9），1280×720 / density 240
- 样本：3 本私有测试样本推到 `/sdcard/Download`（公开仓库已匿名化，后续已由 `2026-12-17` 合成干净样本归档替代）
  - `样本D.txt`（GB18030，3.7MB）
  - `样本G.txt`（UTF-8）
  - `ch64_orig.txt`（UTF-8 片段）

## 操作序列

```powershell
adb install -r build\app\outputs\flutter-apk\app-debug.apk
adb push <书> /sdcard/Download/<书>
adb shell am start -n dev.minimalreader.minimal_reader/.MainActivity
adb shell input tap 1248 76      # 导入按钮
adb shell input tap 137 265      # 左侧「下载」
adb shell input tap 1206 678     # 「选择」
```

## 结论

| 验证项 | 结果 |
|---|---|
| 目录选择 + **持久授权** | ✅ 再次点导入会弹「扫描上次的」 |
| 扫描 + 编码检测 | ✅ gb18030 / 192 章 / 1931492 字，**与 PC 端 verify_core 完全一致** |
| 入库 + 列表 | ✅ 顶部显示「新增 3 本」 |
| 增量扫描 | ✅ 再扫显示「未变化 3 本」，列表不重复 |
| 强杀重启 | ✅ 书库仍在 3 本（数据真的落盘） |

## 证据

- `01-导入结果.png`：3 本书入库，含 gb18030 标识

## 由此产生的修复

构建环境的两个坑（不是代码 bug，但阻塞交付）：
1. Gradle 发行版从 `services.gradle.org` 下载在 61.6MB 处 0 KB/s → 换腾讯镜像 + 改用 `-bin`
2. sqlite3 native asset 从 GitHub releases 下载超时 → `hooks.user_defines.sqlite3.url_pattern` 指向 `ghfast.top`

## 未覆盖

**API 28 ≠ Android 11+**：分区存储行为不同，SAF 结论不能外推到 Android 11 及以上。