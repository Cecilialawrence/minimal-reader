# 实验 0 · 打标准确率验证工具包

验证「用 DeepSeek 从书名 + 正文采样判断中文网文流派」能不能达到 **题材层 top-3 命中率 ≥ 85%**（H1b 验收线），并顺带判定「综漫 vs 综漫流」是否需要合并。

> 这是 v0.1 开工前唯一的前置实验。开发任何 UI 之前必须先跑出结论。

## 环境要求

- Python **3.10+**（本机实测 3.13.5）
- **零第三方依赖**：只用标准库（`urllib.request` / `json` / `csv` / `argparse` / `pathlib` / `zipfile`）
- 需要联网 + 一个 DeepSeek API Key（dry-run 不需要）
- ⚠️ **本机环境注意**：裸 `python` 是本机 Microsoft Store 的占位符（执行直接 exit 1，不出任何输出）。
  请用全路径调用：
  `C:\Users\zhang\AppData\Local\Programs\Python\Python313\python.exe`
  或把 `...\Programs\Python\Python313\` 在 PATH 里排到 `WindowsApps` 之前。下文所有 `python xxx` 命令都请按此替换。

## 目录说明

```
experiment0/
├── vocab_v1.2.json      受控词表（唯一权威：docs/05 第 9 节）
├── prompt_template.md   打标提示词模板
├── run_experiment.py    主脚本
├── samples/             冒烟测试样本（仅验证流程，不代表真实数据分布）
└── out/                 运行产物（自动创建）
```

`out/` 是运行产物目录（自动创建），其中 `_enc_test/` 是编码检测的自测样本、`labels_smoke_example.csv` 是冒烟测试用的假标注（**不是真实人工基准**），都可随时删除。

`samples/` 里的三个短文本是我自己写的，**只用于验证脚本能跑通**。它们刻意堆了特征词，**不代表你真实书库的数据分布**，绝对不能拿它们的跑分当结论。

---

## 三步走

### 第 1 步：准备书籍目录

挑 **20 本你熟悉、且能自己判断流派**的书，放到一个目录里（TXT/EPUB 都行，递归扫描）。建议覆盖：

- ≥ 3 个题材（例如 修仙 / 综漫 / 都市 / 玄幻）
- ≥ 3 个结构（例如 升级流 / 系统流 / 苟道流 / 无感情线）
- **至少 3 本是真的综漫**，否则「综漫 vs 综漫流」共现率这一项无法判定

先验一下编码识别对不对：

```
python run_experiment.py --dir <你的书目录> --encoding-detect
```

重点看「判定」列：出现「不确定」的书，说明编码启发式校验没过，先单独处理掉（否则打标输入是乱码，结论无意义）。

关于识别结果的两个说明：
- GBK 文件会被识别成 `gb18030`，这是**正常且正确的**（GBK ⊂ GB18030，解出的文本一致）。
- BIG5 繁体文本已实测可正确识别（靠"字符是否落在 CJK 基本区"判定，不依赖简体字表）。

### 第 2 步：生成标注模板并人工标注

```
python run_experiment.py --dir <你的书目录> --label-out labels.csv
```

打开 `labels.csv`（UTF-8 BOM，Excel 可直接打开），填这几列：

| 列 | 填什么 |
|---|---|
| `human_l1` | L1 大类，可留空（留空会用 `human_genre_1` 反查） |
| `human_genre_1/2/3` | 题材层 top-3，多个用 `/` 分隔 |
| `human_structure_1/2` | 结构层 top-2 |
| `human_romance` | 感情线（无女主就填「无感情线」） |
| `notes` | 备注，随便写 |

> ⚠️ **两条纪律，违反就没法用**：
> 1. **人工基准必须由产品负责人本人标注。** 标的是"你的口味"，不是"客观真理"。
> 2. **标注时不得先看模型输出**（不要先跑打标或先看 `out/raw_results.jsonl`）。看完模型答案再标，等于自己给自己发答案，命中率会虚高十几个点。

建议顺序：**先全部标完 → 再跑打标 → 再出报告**。

### 第 3 步：跑实验出报告

先用 `--dry-run` 确认流程通（不调 API、不花钱）：

```
python run_experiment.py --dir <你的书目录> --dry-run
```

再跑真实打标（需要 Key）：

```powershell
$env:DEEPSEEK_API_KEY = "sk-xxxx"
python run_experiment.py --dir <你的书目录>
```

最后出报告：

```
python run_experiment.py --report labels.csv
```

产物：

- `out/raw_results.jsonl` —— 每本书的编码、采样长度、特征词统计、模型原始输出、校验后的结果
- `out/report.md` —— 准确率报告

---

## 报告看什么

| 指标 | 决策含义 |
|---|---|
| **题材 top-3 命中率 ≥ 85%** | H1b 通过，可以开工 |
| 80%~85% | 边缘，改提示词或采样后重测一轮 |
| < 80% | 不通过，先查采样是否被广告/楔子污染 |
| **结构 top-3 比题材低 15 个点以上** | 建议砍掉结构标签，只留题材层 |
| **低置信度（< 0.6）占比 > 20%** | H4 不达标，手动确认成本过高 |
| **综漫/综漫流共现率 > 85%** | 两者等价，合并，保留题材「综漫」 |
| 共现率 < 60% | 两个标签都有独立价值，保留 |

## 参数速查

| 参数 | 说明 |
|---|---|
| `--dir` | 书籍目录，默认 `samples/` |
| `--encoding-detect` | 只做编码检测，不打标 |
| `--dry-run` | 用内置 mock 跑通全流程，不调用 API |
| `--label-out CSV` | 生成人工标注模板 |
| `--report CSV` | 与人工标注对比，出报告 |
| `--limit N` | 只处理前 N 个文件（调试用） |

环境变量：`DEEPSEEK_API_KEY`（必填）、`DEEPSEEK_BASE_URL`（默认 `https://api.deepseek.com`）、`DEEPSEEK_MODEL`（默认 `deepseek-chat`）。

请求参数：`response_format: json_object`、`temperature 0.2`、超时 30s、并发 ≤5、失败按 1s/2s/4s 指数退避。

## 成本

单本请求 = 完整词表 + 模板正文 + 三段采样（约 2500 字），实测 prompt **约 4700~5200 字符（约 3000~4000 token）**，输出约 200 token。

20 本 ≈ 8~12 万 token，DeepSeek 现价下 **约 0.2~0.5 元/轮**，跑三轮也在 2 元以内。成本不是这个实验的约束。

> 省钱小技巧：词表是固定前缀，可以挪到 system 消息里复用，DeepSeek 的上下文缓存会命中重复前缀，单价还能再降。当前实现为了简单，每本都发完整 prompt。

## 常见问题

**报告里所有指标都是 n/a？** CSV 的 `file` 列必须和文件名**完全一致**（含扩展名）。

**某本书打标失败并提示 API 调用失败？** 检查 Key、网络、余额；脚本已自动重试 3 次。

**编码判定"不确定"？** 说明该文件可能是少见编码或本身损坏。可以在 `--encoding-detect` 输出里看常用字占比，必要时手动转码后再测。

**能不能不标注直接出结论？** 不能。没有人工基准的命中率是自说自话，写进作品集就是假数据。