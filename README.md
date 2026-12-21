# 极简阅读器（minimal-reader）

> 本地网文 TXT 书库与极简纸质书阅读器：导入本地文件夹 → 自动编码识别/去重/分章 → **AI 自动重建流派标签** → **包含(AND) + 排除(OR) 组合筛选** → 随机挑书与沉浸续读。

[![Version](https://img.shields.io/badge/version-v0.2.0%20MVP-6E4E37)](pubspec.yaml)
[![License: MIT](https://img.shields.io/badge/License-MIT-5C6B4E.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-Android%2010%2B-lightgrey)](android/)

---

## 界面预览（「素纸 · 墨韵」纸书风 + 全局护眼模式）

| 纸书主题 · 书库（文字封面） | 纸书主题 · 沉浸阅读（书眉/页脚） | 护眼主题 · 书库 | 低置信度待确认队列 |
| :---: | :---: | :---: | :---: |
| ![纸书书库](docs/验证记录/2026-12-21-1918-v0.2-纸质书界面美化/01-library-paper-theme-API34.png) | ![纸书阅读](docs/验证记录/2026-12-21-1918-v0.2-纸质书界面美化/02-reader-paper-header-footer-API34.png) | ![护眼书库](docs/验证记录/2026-12-21-1918-v0.2-纸质书界面美化/05-library-eyecare-theme-API34.png) | ![待确认页](docs/验证记录/2026-12-21-1737-v0.2-跨章翻页与打标进度/07-pending-review-page-API34.png) |

---

## 核心特性（v0.2.0 MVP）

- **本地 TXT 批量导入与硬核解析**
  - Android SAF 持久目录授权、递归扫描与增量跳过（仅按修改时间/大小跳过未变更文件）。
  - 自动识别 **UTF-8 / UTF-8-BOM / GBK(GB18030，含容错) / BIG5 / UTF-16 LE & BE**，支持阅读内手动切换编码并重索引。
  - 正则分章 + 连续目录页过滤 + 孤立短章合并 + 无章定长降级 + 盗版水印清洗与 CRLF 规范化。
  - 字节级 SHA-256 自动去重（isolate 计算）+ 清洗后正文近似重复标记（绝不误杀合并）。
- **AI 自动打标管线（受控词表 v1.4）**
  - 内置 60 项冻结受控词表（[net-novel.zh.json](assets/vocab/net-novel.zh.json)：11 大类 / 28 题材 / 16 流派结构 / 5 感情线），强校验并丢弃词表外造词，防止标签碎片化。
  - `> 1 MB` 大文件按开头 / 30% / 70% 三段字节区间懒读采样 + 特征词**每万字密度**与停用组合统计。
  - 兼容 DeepSeek 与任意 OpenAI 兼容接口（可自定义 Base URL / 模型）；异步后台队列（并发上限 ≤ 5、失败退避重试、401 鉴权错误立即暂停、杀进程断点续跑）。
  - 严格遵守 **`manual > site > llm`** 合并优先级（绝不覆盖用户手动修改）；低置信度（`< 0.6`）或校验异常自动进入「待确认」队列并展示 AI 判断依据。
  - **隐私与零 Key 降级**：API Key 仅存于本机加密存储（优先 `AndroidKeyStore` AES-256-GCM，残缺 Keymaster HAL 设备自动降级为 `MODE_PRIVATE` 私有 AES-GCM），绝不写入 SQLite 或日志；不填 Key 也可完整作为本地阅读器与手动打标工具使用。
- **组合筛选与挑书**
  - 支持 **包含（AND）+ 排除（OR）** 组合筛选（如「包含升级流，排除系统流」）、**仅看未归类**、**仅看待确认**。
  - 数据库级书名 / 作者 / 自由标签（IP）防抖搜索，分页加载突破大书库截断。
  - 当前筛选结果内不放回「随机挑一本」，顶部「继续阅读」一键续读。
- **极简纸质书阅读体验**
  - 全局三套纸感主题（**纸书**宣纸白 / **护眼**温润羊皮纸 / **深色**暖炭黑）实时切换并持久化；TXT 自动生成 32 开文字封面。
  - 按章真实字节 seek 懒加载 + 10 章 LRU 缓存（大书秒开），倍增探测分页 + LRU 页缓存。
  - **左右分页 / 上下滚动双模式**，横竖屏均支持章末滑动自动进入下一章、章首回滑自动返回上一章末尾；双锚点强杀续读（章节标题 + 20 字指纹）。

---

## 快速开始

### 1. 直接安装 Android APK
前往本仓库 **Releases** 页面下载 `minimal-reader-v0.2.0.apk` 安装（要求 Android 10+ / API 29+）。

### 2. 从源码构建

环境要求：Flutter 3.24+（本仓库使用 Flutter 3.50 / Dart 3.14）、Android SDK（API 35/36）。

```bash
git clone https://github.com/Cecilialawrence/minimal-reader.git
cd minimal-reader
flutter pub get
flutter test --concurrency=1
flutter build apk --release
```

> **中国大陆网络构建提示**：
> 1. 可先设置镜像环境变量：`PUB_HOSTED_URL=https://pub.flutter-io.cn` 与 `FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn`。
> 2. 若 `sqlite3` 原生资产从 GitHub Releases 下载超时，可取消 `pubspec.yaml` 末尾 `hooks.user_defines.sqlite3.url_pattern` 的注释。
> 3. 如需正式签名构建，在 `android/key.properties`（已被 `.gitignore` 忽略）中填入 `storeFile`、`storePassword`、`keyAlias`、`keyPassword`；未配置时自动回退 debug 签名。

### 3. 配置 AI 自动打标（可选）
打开 App → 右上角 **设置** → 填入 DeepSeek（或任意 OpenAI 兼容服务）的 API Key → 点「测试连接」→「保存配置」即可。

---

## 架构与目录结构（三层分离）

`lib/core/` 保持 **100% 纯 Dart**（0 Flutter / 平台 / UI 反向依赖），便于离线单测与后续跨端复用。

```text
lib/
├── app/                     # Riverpod 3 全局 Provider、纸书/护眼/深色全局主题
├── core/                    # 纯 Dart 核心层（0 Flutter 依赖）
│   ├── data/                # Drift schema v4、VocabLoader、BookQueries、TagService、BookService、RandomBookPicker
│   ├── domain/              # TagLayer / ContentRating / TagSource 枚举
│   ├── import/              # FileSource、DirectoryPicker、BookImporter、txt_parser、文件名解析
│   ├── parser/              # EncodingDetector（含 BIG5/GBK 容错）、ChapterSplitter
│   ├── reader/              # Paginator（倍增探测）、ReadingPosition（双锚点）、ReaderSettings
│   ├── tagging/             # AI 打标引擎（采样/每万字密度/Prompt/强校验/OpenAI 客户端/队列/SecretStore）
│   └── utils/               # TextCleaner（含行号映射与水印清洗）
├── features/                # UI（library / reader / settings / tagging）
├── platform/                # Android SAF 桥接、AndroidKeyStore 桥接、按章与打标懒加载、数据库落盘
└── main.dart                # 词表 v1.4 同步 + ProviderScope + 断点任务恢复
```

---

## 文档与质量状态

- **静态检查**：`flutter analyze` **0 issues**，`lib/core/` 反向依赖 **0**
- **自动化测试**：`flutter test --concurrency=1` **145/145 通过**（17 个测试文件）
- **完整设计—实验—验证档案**：见 [docs/README.md](docs/README.md) 与 [docs/验证记录/README.md](docs/验证记录/README.md)

## 后续路线（Roadmap）

- [ ] EPUB 解析与图文混排（F5）
- [ ] 大规模性能压测（300 本导入 / 50MB 单本 / 1000 本筛选 / 长时间内存）
- [ ] 书签管理（F16）与疑似重复书合并确认界面
- [ ] Windows 桌面端适配（暂缓）

## License

本项目采用 [MIT License](LICENSE) 开源。
