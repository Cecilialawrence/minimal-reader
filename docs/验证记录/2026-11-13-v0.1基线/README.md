# 2026-11-13 · v0.1 基线验证

## 目标

确认 core 层（编码检测 / 文本清洗 / 分章 / 数据库）在 26 本真实网文上成立，
并且「章节区间」与「源文件字节位置」的语义是被证明过的，而不是猜的。

## 命令与原始输出

| 命令 | 输出文件 |
|---|---|
| `flutter analyze` | `flutter-analyze.txt` |
| `flutter test --concurrency=1` | `flutter-test.txt` |
| `dart run tool/verify_core.dart scripts/experiment0/books` | `verify-core.txt` |
| `dart run tool/probe_offsets.dart scripts/experiment0/books` | `probe-offsets.txt` |

## 结论

- 编码：**不确定 0/26**（utf-8 ×20、gb18030 ×3、utf-8-sig ×3），平均 647ms/本
- 分章：降级 4/26（都是碎片/片段文件，属预期）
- 静态检查：`flutter analyze` 0 issues
- 测试：全绿
- **GB18030 文件用 UTF-8 长度换算字节偏移，误差最大 1,076,502 字节**（《地错》）
- **清洗导致章节偏移漂移最大 82,956 字符**（《柯南》）

## 由此产生的修复

1. `charToByteOffsets` 增加 `encoding` 参数（按源编码累加，不再一律按 UTF-8）
2. `chapters` 增加 `charStart` / `charEnd`（schema v2），明确 byte 列是「按源编码换算」而非源文件偏移
3. `books` 增加 `sourceModified`，供增量扫描
4. isolate 闭包移出实例方法（否则携带 `AppDatabase` 无法发送）