# 2026-11-14 · 手动打标（F12）+ 包含/排除筛选（F9）

## 目标

兑现 PRD 里最有辨识度的那句话：**「选升级流，排除系统流」**。

## 实现

| 位置 | 能力 |
|---|---|
| `core/data/tag_service.dart` | 打标/取消/新建，全部幂等；手动标签标记 `source=manual`、置信度 1.0 |
| `core/data/tag_seed.dart` | 首次启动写入 8 个预设标签（升级流/系统流/无敌流/无女主/单女主/热血/轻松/慢热） |
| `features/library/tag_sheet.dart` | 长按书 → 打标面板，点选立即落库 |
| `features/library/filter_sheet.dart` | 每个标签可选「包含」或「排除」，顶部写明语义 |
| `features/library/library_page.dart` | 筛选条展示当前条件；列表显示书已有标签；筛选无结果给出清除入口 |

筛选语义**刻意不对称**：
- 包含多选 = **同时具备**（AND）
- 排除多选 = **命中任意一个就隐藏**（OR）

## 真机操作序列（独立 AVD，端口 5556）

```powershell
adb -s emulator-5556 shell input swipe 360 340 360 340 900   # 长按第一本书
adb -s emulator-5556 shell input tap 117 868                  # 点「升级流」
adb -s emulator-5556 shell input tap 615 1191                 # 完成
# 第二本同理打「系统流」
adb -s emulator-5556 shell input tap 620 211                  # 打开筛选
adb -s emulator-5556 shell input tap 467 478                  # 升级流 → 包含
adb -s emulator-5556 shell input tap 604 1068                 # 系统流 → 排除
adb -s emulator-5556 shell input tap 615 1188                 # 应用
```

## 结论

| 场景 | 结果 |
|---|---|
| 长按打标面板 | ✅ 显示 8 个预设标签，点选即落库 |
| 两本书分别打标 | ✅ 《地错》→升级流、《斗破》→系统流，列表各自显示标签 |
| 新建标签 | ✅ 输入框 + 添加（widget 测试覆盖） |
| 筛选面板 | ✅ 每个标签两个 chip：包含 / 排除 |
| **包含升级流 + 排除系统流** | ✅ 只剩《地错》；含系统流的《斗破》被排除；无标签的两本也因不满足包含条件被排除 |
| 筛选条 | ✅ 显示「包含·升级流」「排除·系统流」，并出现清除按钮 |
| 筛选无结果 | ✅ 给出「没有符合筛选的书 + 清除筛选」（widget 测试覆盖） |

## 证据

| 文件 | 含义 |
|---|---|
| `01-长按打标-预设标签.png` | 打标面板，8 个预设标签 |
| `02-两本书分别打标.png` | 列表显示各自标签 |
| `03-筛选面板.png` | 包含/排除双 chip |
| `04-包含升级流排除系统流-只剩地错.png` | PRD 场景结果 |

## 由此产生的修复

**预设标签词表**：真机验证时发现 `adb shell input text` 注入中文会抛
`NullPointerException`（Android 不支持非 ASCII 注入）。这本来只是个测试障碍，
但它暴露了真实体验缺口——**第一次打标不该从"自己输入一个标签"开始**。
于是加了 `seedTagsIfEmpty`：首次启动写入 8 个常用标签，已有标签时跳过（幂等，有测试）。

## 设备身份事故（重要）

本轮之前，我把 BlueStacks 暴露的 `emulator-5554` 误认成 Android SDK 的 AVD，
在用户设备上禁用了一个游戏并改了整机分辨率。恢复方式与规则已写入记忆：
- 每条 adb 命令必须带 `-s <设备>`，先 `adb devices -l` 核对型号
- `SM-G998B` = 用户的 BlueStacks，`sdk_gphone64_x86_64` = 我的 AVD
- 本轮验证使用 `-port 5556` 启动独立 AVD，全程 `-s emulator-5556`，未接触 5554