import 'dart:convert';

import '../data/vocab_loader.dart';
import '../domain/tag.dart';
import 'tag_models.dart';

/// 模型输出 JSON 解析与受控词表强校验器。
///
/// 职责：
/// 1. 剥离模型偶发包裹的 Markdown 代码块（` ```json ... ``` `）；
/// 2. 编号归一化（`AG05` → `成人同人`、`S01` → `升级流`）；
/// 3. 丢弃所有词表外标签（防近义词碎片化），并记录 [TaggingOutput.droppedTags]；
/// 4. 执行成人向互斥与跳过层规则、`genre ⊆ l1` 层级约束、感情线互斥、每层上限截断；
/// 5. 判定 `needsReview`（低置信度 `< 0.6`、丢弃词表外标签、层级/互斥冲突或未命中任何题材/大类）。
class TagValidator {
  TagValidator._();

  static const double lowConfidenceThreshold = 0.6;
  static const String adultL1Name = '成人向';
  static const Set<String> _multiRomance = {'多女主', '后宫', '修罗场'};

  static final RegExp _leadingFence = RegExp(r'^```[a-zA-Z0-9_-]*\s*');
  static final RegExp _trailingFence = RegExp(r'\s*```$');

  static Map<String, Object?> parseJsonContent(String raw) {
    var s = raw.trim();
    if (s.startsWith('```')) {
      s = s.replaceFirst(_leadingFence, '');
      s = s.replaceFirst(_trailingFence, '');
      s = s.trim();
    }
    final decoded = json.decode(s);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('模型返回的 JSON 根节点不是对象');
    }
    return decoded;
  }

  static TaggingOutput validate(
    Map<String, Object?> obj,
    VocabData vocab, {
    TagSource source = TagSource.llm,
  }) {
    final issues = <String>[];
    final droppedTags = <String>[];
    final codeMap = vocab.codeToName;

    List<String> pickList(String key, Set<String> allowed, int limit) {
      final raw = obj[key];
      final List<Object?> vals;
      if (raw == null) {
        vals = const [];
      } else if (raw is List) {
        vals = raw;
      } else {
        issues.add('$key 不是数组，已重置');
        vals = const [];
      }

      final clean = <String>[];
      final dropped = <String>[];
      for (final item in vals) {
        if (item == null) continue;
        var name = item.toString().trim();
        if (name.isEmpty) continue;
        final mapped = codeMap[name.toUpperCase()];
        if (mapped != null) name = mapped;
        if (allowed.contains(name)) {
          if (!clean.contains(name)) clean.add(name);
        } else {
          dropped.add(name);
          droppedTags.add('$key:$name');
        }
      }
      if (dropped.isNotEmpty) {
        issues.add('$key 丢弃词表外标签: $dropped');
      }
      if (clean.length > limit) {
        issues.add('$key 超出上限 $limit，已截断');
        return clean.sublist(0, limit);
      }
      return clean;
    }

    var l1 = pickList('l1', vocab.namesOfLayer('l1'), vocab.limitFor('l1', 2));
    var genre =
        pickList('genre', vocab.namesOfLayer('genre'), vocab.limitFor('genre', 3));
    var structure = pickList(
      'structure',
      vocab.namesOfLayer('structure'),
      vocab.limitFor('structure', 3),
    );
    var romance = pickList(
      'romance',
      vocab.namesOfLayer('romance'),
      vocab.limitFor('romance', 2),
    );

    final freeLimit = vocab.limitFor('free_tags', 5);
    final rawFree = obj['free_tags'];
    final freeTags = <String>[];
    if (rawFree is List) {
      for (final item in rawFree) {
        if (item == null) continue;
        final trimmed = item.toString().trim();
        if (trimmed.isNotEmpty && !freeTags.contains(trimmed)) {
          freeTags.add(trimmed);
          if (freeTags.length >= freeLimit) break;
        }
      }
    }

    var hasHierarchyMismatch = false;
    var hasConflict = false;

    // 1) 成人向跨层规则：与常规 L1 互斥，且跳过 structure / romance。
    if (l1.contains(adultL1Name)) {
      if (l1.length > 1) {
        final removed = l1.where((x) => x != adultL1Name).toList();
        l1 = [adultL1Name];
        issues.add('成人向与常规 L1 互斥，已移除: $removed');
        hasHierarchyMismatch = true;
      }
      if (vocab.adultSkipLayers.contains('structure') && structure.isNotEmpty) {
        issues.add('成人向跳过 structure 层，已清空: $structure');
        structure = const [];
      }
      if (vocab.adultSkipLayers.contains('romance') && romance.isNotEmpty) {
        issues.add('成人向跳过 romance 层，已清空: $romance');
        romance = const [];
      }
    }

    // 2) 两级判定契约：genre 必须属于已选 l1 下辖。
    if (l1.isNotEmpty && genre.isNotEmpty) {
      final allowedFromL1 = <String>{
        for (final name in l1) ...?vocab.l1ToGenres[name],
      };
      final kept = <String>[];
      final bad = <String>[];
      for (final g in genre) {
        if (allowedFromL1.contains(g)) {
          kept.add(g);
        } else {
          bad.add(g);
        }
      }
      if (bad.isNotEmpty) {
        genre = kept;
        issues.add('genre 与已选 l1 不一致，已移除: $bad');
        hasHierarchyMismatch = true;
      }
    } else if (l1.isEmpty && genre.isNotEmpty) {
      issues.add('genre 非空但 l1 为空，已移除: $genre');
      genre = const [];
      hasHierarchyMismatch = true;
    }

    // 3) 感情线互斥规则：无感情线与其它全互斥；单女主与多女主/后宫/修罗场互斥。
    if (romance.contains('无感情线') && romance.length > 1) {
      if (romance.first == '无感情线') {
        romance = ['无感情线'];
      } else {
        romance = romance.where((r) => r != '无感情线').toList();
      }
      issues.add('感情线「无感情线」与其它标签互斥，已按首选保留');
      hasConflict = true;
    }
    if (romance.contains('单女主') && romance.any(_multiRomance.contains)) {
      if (romance.first == '单女主') {
        romance = ['单女主'];
      } else {
        romance = romance.where((r) => r != '单女主').toList();
      }
      issues.add('感情线「单女主」与多女主/后宫/修罗场互斥，已按首选保留');
      hasConflict = true;
    }

    // 4) 置信度钳制到 [0, 1]，保留 3 位小数。
    double conf;
    final rawConf = obj['confidence'];
    if (rawConf is num) {
      conf = rawConf.toDouble();
    } else if (rawConf is String) {
      final parsed = double.tryParse(rawConf.trim());
      if (parsed == null) {
        conf = 0.0;
        issues.add('confidence 非数值');
      } else {
        conf = parsed;
      }
    } else {
      conf = 0.0;
      issues.add('confidence 缺失或非数值');
    }
    if (conf.isNaN || conf.isInfinite) {
      conf = 0.0;
      issues.add('confidence 非法');
    }
    conf = conf.clamp(0.0, 1.0);
    conf = (conf * 1000).round() / 1000.0;

    final reason = (obj['reason'] ?? '').toString().trim();
    if (reason.isEmpty) {
      issues.add('reason 为空');
    }

    final needsReview = conf < lowConfidenceThreshold ||
        droppedTags.isNotEmpty ||
        hasHierarchyMismatch ||
        hasConflict ||
        (l1.isEmpty && genre.isEmpty);

    return TaggingOutput(
      l1: l1,
      genre: genre,
      structure: structure,
      romance: romance,
      freeTags: freeTags,
      confidence: conf,
      reason: reason,
      vocabVersion: vocab.version,
      source: source,
      droppedTags: droppedTags,
      issues: issues,
      needsReview: needsReview,
    );
  }
}
