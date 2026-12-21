import '../data/vocab_loader.dart';
import 'tag_models.dart';

/// 构造受控词表 v1.4 打标提示词。
///
/// 移植自 `scripts/experiment0/prompt_template.md` 与 `run_experiment.py`，
/// 并直接用 `StringBuffer` 拼接，避免书名/正文里若出现 `{{...}}` 字面量导致二次替换。
class PromptBuilder {
  PromptBuilder._();

  static String build(VocabData vocab, TaggingInput input) {
    final limitL1 = vocab.limitFor('l1', 2);
    final limitGenre = vocab.limitFor('genre', 3);
    final limitStructure = vocab.limitFor('structure', 3);
    final limitRomance = vocab.limitFor('romance', 2);
    final limitFree = vocab.limitFor('free_tags', 5);

    final l1Entries = vocab.entriesOfLayer('l1');
    final genreEntries = vocab.entriesOfLayer('genre');
    final structureEntries = vocab.entriesOfLayer('structure');
    final romanceEntries = vocab.entriesOfLayer('romance');

    final l1Rows = [
      for (final e in l1Entries) [e.name, e.genres.join('、')],
    ];
    final genreRows = [
      for (final e in genreEntries) [e.code ?? '', e.name, e.criteria ?? ''],
    ];
    final structureRows = [
      for (final e in structureEntries) [e.code ?? '', e.name, e.criteria ?? ''],
    ];
    final romanceRows = [
      for (final e in romanceEntries) [e.code ?? '', e.name, e.criteria ?? ''],
    ];
    final groupRows = [
      for (final g in vocab.structureGroups)
        [g.name, g.members.join(' / '), g.rule],
    ];
    final romanceRuleRows = [
      for (final r in vocab.romanceRules) [r.name, r.rule],
    ];
    final crossRows = [
      for (final c in vocab.crossLayerRules)
        [
          c.name,
          // 冻结词表 JSON v1.4 规则说明里有一处旧称「同人流」，实际标签为「成人同人」(AG05)。
          c.rule.replaceAll('武侠流/同人流/其它', '武侠流/成人同人/其它'),
        ],
    ];

    final midRatio = (vocab.sampling.midRatio * 100).round();
    final tailRatio = (vocab.sampling.tailRatio * 100).round();
    final author =
        (input.author != null && input.author!.trim().isNotEmpty)
            ? input.author!.trim()
            : '（未知）';
    final head = input.samples.head.isNotEmpty ? input.samples.head : '（无）';
    final mid = input.samples.mid.isNotEmpty ? input.samples.mid : '（无）';
    final tail = input.samples.tail.isNotEmpty ? input.samples.tail : '（无）';

    final buf = StringBuffer()
      ..writeln('你是中文网文流派标注员。你的任务：阅读一本书的书名、作者（可能缺失）与若干段正文采样，判断它属于哪些流派。')
      ..writeln()
      ..writeln('## 一、最重要的规则')
      ..writeln()
      ..writeln('1. **你只能从下方给定的词表中挑选标签。词表之外的标签一律不许输出。** 宁可少选，不许造词。请输出标签**名称**而非编号。')
      ..writeln('2. **两级判定，必须按顺序**：')
      ..writeln('   - 第一步：先从 L1 大类里选 ≤ $limitL1 个（这一层只有 ${l1Entries.length} 个候选，先定大方向）')
      ..writeln('   - 第二步：只在**你已选中的 L1 大类下辖的题材**里选 ≤ $limitGenre 个细分标签')
      ..writeln('   - 如果细分标签不属于你选中的 L1 大类，视为错误，必须重选')
      ..writeln('3. 结构层选 ≤ $limitStructure 个，感情线选 ≤ $limitRomance 个，自由标签选 ≤ $limitFree 个。')
      ..writeln('4. `reason` **必填**，一句话说清判断依据（例如"书名含修仙，正文出现筑基/突破，有系统面板与任务奖励"）。没有依据的标签不可信。')
      ..writeln('5. `confidence` 取 0~1 的小数，表示你对**题材层**判断的整体把握。证据薄弱时给低分（< 0.6），不要硬给高分。')
      ..writeln('6. **只输出纯 JSON**，不要 markdown 代码块，不要任何解释性文字，不要前后缀。')
      ..writeln()
      ..writeln('## 二、L1 大类 → 题材 映射表')
      ..writeln()
      ..writeln(_mdTable(l1Rows, const ['L1 大类', '下辖题材']))
      ..writeln()
      ..writeln('## 三、题材层候选（只能从这里选）')
      ..writeln()
      ..writeln(_mdTable(genreRows, const ['编号', '标签', '判据']))
      ..writeln()
      ..writeln('## 四、结构层候选（只能从这里选）')
      ..writeln()
      ..writeln(_mdTable(structureRows, const ['编号', '标签', '判据']))
      ..writeln()
      ..writeln('## 五、感情线候选（只能从这里选）')
      ..writeln()
      ..writeln(_mdTable(romanceRows, const ['编号', '标签', '判据']))
      ..writeln()
      ..writeln('## 六、结构层近义组判据（必须区分，不要几个一起乱打）')
      ..writeln()
      ..writeln(_mdTable(groupRows, const ['组', '成员', '规则']))
      ..writeln()
      ..writeln('## 七、感情线互斥规则（必须遵守）')
      ..writeln()
      ..writeln(_mdTable(romanceRuleRows, const ['标签', '规则']))
      ..writeln()
      ..writeln('## 八、跨层规则')
      ..writeln()
      ..writeln(_mdTable(crossRows, const ['规则', '说明']))
      ..writeln();

    if (vocab.adultNote.isNotEmpty) {
      buf
        ..writeln('成人向补充说明：${vocab.adultNote}')
        ..writeln();
    }

    buf
      ..writeln('特别强调「综漫」与「综漫流」：')
      ..writeln('- **综漫（题材）**：故事世界的来源是动漫/轻小说/IP 作品。**只有单一作品（例如纯火影同人）也打综漫。**')
      ..writeln('- **综漫流（结构）**：主角在 **≥ 3 个不同的动漫/IP 世界**之间穿越或往返。单一世界**不要**打综漫流。')
      ..writeln()
      ..writeln('## 九、特征词密度统计（仅供参考，词频高不等于结构成立）')
      ..writeln();

    if (input.scannedChars > 0) {
      buf.writeln(
        '以下是在约 ${input.scannedChars} 字扫描样本中统计到的结构层特征词**每万字密度**'
        '（已过滤常见日常/修辞停用组合，0 次的不列出；**仅供参考，词频高不等于结构成立，不得替代你的上下文判断**）：',
      );
    } else {
      buf.writeln(
        '以下是从正文中统计到的结构层特征词**每万字密度**（仅供参考，词频高不等于结构成立）：',
      );
    }
    buf.writeln();

    if (input.featureStats.isEmpty) {
      buf.writeln('- （无命中，可能是采样过短或文本不含典型特征词）');
    } else {
      for (final stat in input.featureStats) {
        buf.writeln(
          '- ${stat.tag}: ${stat.densityPer10k.toStringAsFixed(2)} 次/万字（命中 ${stat.count} 次）',
        );
      }
    }

    buf
      ..writeln()
      ..writeln('## 十、本书信息')
      ..writeln()
      ..writeln('- 书名：${input.title}')
      ..writeln('- 作者：$author')
      ..writeln('- 书籍文本长度：约 ${input.textLength} 字');

    if (input.isFragment) {
      buf.writeln('- 片段提示：该文件疑似章节片段或短篇，请按整书主体谨慎判定；证据不足时请降低 `confidence`。');
    }

    buf
      ..writeln()
      ..writeln('### 采样一（开头，约 ${input.samples.head.length} 字）')
      ..writeln()
      ..writeln(head)
      ..writeln()
      ..writeln('### 采样二（正文 $midRatio% 处，约 ${input.samples.mid.length} 字）')
      ..writeln()
      ..writeln(mid)
      ..writeln()
      ..writeln('### 采样三（正文 $tailRatio% 处，约 ${input.samples.tail.length} 字）')
      ..writeln()
      ..writeln(tail)
      ..writeln()
      ..writeln('## 十一、输出格式（严格按此结构，纯 JSON）')
      ..writeln()
      ..writeln('{')
      ..writeln('  "l1": ["从 L1 大类表中选，≤ $limitL1 个"],')
      ..writeln('  "genre": ["从已选 L1 下辖的题材中选，≤ $limitGenre 个"],')
      ..writeln('  "structure": ["从结构层选，≤ $limitStructure 个"],')
      ..writeln('  "romance": ["从感情线选，≤ $limitRomance 个"],')
      ..writeln('  "free_tags": ["IP名/具体设定等自由标签，≤ $limitFree 个，可为空数组"],')
      ..writeln('  "confidence": 0.0,')
      ..writeln('  "reason": "一句话依据",')
      ..writeln('  "vocabVersion": "${vocab.version}"')
      ..writeln('}')
      ..writeln()
      ..writeln('如果确实无法判断（例如采样全是乱码或空白），输出：')
      ..write(
        '{"l1":[],"genre":[],"structure":[],"romance":[],"free_tags":[],'
        '"confidence":0.0,"reason":"采样内容无法判断","vocabVersion":"${vocab.version}"}',
      );

    return buf.toString();
  }

  static String _mdTable(List<List<String>> rows, List<String> headers) {
    final out = StringBuffer()
      ..writeln('| ${headers.map(_cell).join(' | ')} |')
      ..writeln('| ${headers.map((_) => '---').join(' | ')} |');
    for (final row in rows) {
      out.writeln('| ${row.map(_cell).join(' | ')} |');
    }
    return out.toString().trimRight();
  }

  static String _cell(String raw) =>
      raw.replaceAll('|', r'\|').replaceAll(RegExp(r'[\r\n]+'), ' ').trim();
}
