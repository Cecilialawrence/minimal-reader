import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

/// 受控词表单条定义（来自 `assets/vocab/net-novel.zh.json`）。
class VocabTagDef {
  const VocabTagDef({
    required this.name,
    required this.layer,
    this.code,
    this.criteria,
    this.genres = const [],
  });

  final String name;
  final String layer;
  final String? code;
  final String? criteria;

  /// 仅 `l1` 大类有值：其下辖的题材名称列表。
  final List<String> genres;
}

/// 词表规定的三段采样与特征词扫描参数。
class VocabSampling {
  const VocabSampling({
    this.headChars = 1500,
    this.midChars = 500,
    this.midRatio = 0.3,
    this.tailChars = 500,
    this.tailRatio = 0.7,
    this.featureScanMaxChars = 3000000,
  });

  final int headChars;
  final int midChars;
  final double midRatio;
  final int tailChars;
  final double tailRatio;
  final int featureScanMaxChars;
}

/// 结构层近义组规则。
class VocabRuleGroup {
  const VocabRuleGroup({
    required this.name,
    required this.members,
    required this.rule,
  });

  final String name;
  final List<String> members;
  final String rule;
}

/// 具名规则（用于感情线互斥规则、跨层规则）。
class VocabNamedRule {
  const VocabNamedRule({required this.name, required this.rule});

  final String name;
  final String rule;
}

/// 已弃用标签说明。
class VocabDeprecatedDef {
  const VocabDeprecatedDef({
    required this.code,
    required this.name,
    this.movedTo,
  });

  final String code;
  final String name;
  final String? movedTo;
}

/// 解析后的受控词表（含打标提示词与强校验所需的全部索引）。
class VocabData {
  const VocabData({
    required this.version,
    required this.entries,
    required this.limits,
    this.description = '',
    this.sampling = const VocabSampling(),
    this.l1ToGenres = const {},
    this.genreToL1 = const {},
    this.codeToName = const {},
    this.structureGroups = const [],
    this.romanceRules = const [],
    this.crossLayerRules = const [],
    this.featureWords = const {},
    this.adultSkipLayers = const {'structure', 'romance'},
    this.adultNote = '',
    this.deprecated = const [],
  });

  static const VocabData empty = VocabData(
    version: '0',
    entries: [],
    limits: {},
  );

  final String version;
  final String description;
  final List<VocabTagDef> entries;
  final Map<String, int> limits;
  final VocabSampling sampling;
  final Map<String, Set<String>> l1ToGenres;
  final Map<String, String> genreToL1;

  /// 大写编号 → 标准标签名（如 `AG05` → `成人同人`、`S01` → `升级流`）。
  final Map<String, String> codeToName;
  final List<VocabRuleGroup> structureGroups;
  final List<VocabNamedRule> romanceRules;
  final List<VocabNamedRule> crossLayerRules;
  final Map<String, List<String>> featureWords;
  final Set<String> adultSkipLayers;
  final String adultNote;
  final List<VocabDeprecatedDef> deprecated;

  bool get isEmpty => entries.isEmpty;

  List<VocabTagDef> entriesOfLayer(String layer) =>
      [for (final e in entries) if (e.layer == layer) e];

  Set<String> namesOfLayer(String layer) =>
      {for (final e in entries) if (e.layer == layer) e.name};

  int limitFor(String key, int fallback) => limits[key] ?? fallback;
}

/// 纯 Dart 受控词表加载与同步器（core 层，不依赖 `rootBundle`）。
class VocabLoader {
  VocabLoader._();

  static const String settingSyncedVersionKey = 'vocab.synced_version';

  static VocabData parse(String jsonSource) {
    final map = json.decode(jsonSource) as Map<String, Object?>;
    final version = (map['version'] as String?)?.trim() ?? '1.0';
    final description = (map['description'] as String?)?.trim() ?? '';
    final entries = <VocabTagDef>[];
    final l1ToGenres = <String, Set<String>>{};
    final genreToL1 = <String, String>{};
    final codeToName = <String, String>{};

    void readLayer(String layer) {
      final list = map[layer];
      if (list is! List) return;
      for (final item in list) {
        if (item is Map<String, Object?>) {
          final name = (item['name'] as String?)?.trim();
          if (name == null || name.isEmpty) continue;
          final code = (item['code'] as String?)?.trim();
          final criteria = (item['criteria'] as String?)?.trim();
          final rawGenres = item['genres'];
          final genres = <String>[
            if (rawGenres is List)
              for (final g in rawGenres)
                if (g is String && g.trim().isNotEmpty) g.trim(),
          ];
          entries.add(VocabTagDef(
            name: name,
            layer: layer,
            code: (code != null && code.isNotEmpty) ? code : null,
            criteria: (criteria != null && criteria.isNotEmpty) ? criteria : null,
            genres: genres,
          ));
          if (layer == 'l1') {
            l1ToGenres[name] = genres.toSet();
            for (final g in genres) {
              genreToL1[g] = name;
            }
          }
          if (code != null && code.isNotEmpty) {
            codeToName[code.toUpperCase()] = name;
          }
        } else if (item is String && item.trim().isNotEmpty) {
          entries.add(VocabTagDef(name: item.trim(), layer: layer));
        }
      }
    }

    readLayer('l1');
    readLayer('genre');
    readLayer('structure');
    readLayer('romance');

    final rawLimits = map['limits'];
    final limits = <String, int>{};
    if (rawLimits is Map<String, Object?>) {
      for (final e in rawLimits.entries) {
        if (e.value is num) limits[e.key] = (e.value! as num).toInt();
      }
    }

    final rawSampling = map['sampling'];
    VocabSampling sampling = const VocabSampling();
    if (rawSampling is Map<String, Object?>) {
      sampling = VocabSampling(
        headChars: _readInt(rawSampling['head_chars'], 1500),
        midChars: _readInt(rawSampling['mid_chars'], 500),
        midRatio: _readDouble(rawSampling['mid_ratio'], 0.3),
        tailChars: _readInt(rawSampling['tail_chars'], 500),
        tailRatio: _readDouble(rawSampling['tail_ratio'], 0.7),
        featureScanMaxChars:
            _readInt(rawSampling['feature_scan_max_chars'], 3000000),
      );
    }

    final structureGroups = <VocabRuleGroup>[];
    final rawGroups = map['structure_groups'];
    if (rawGroups is List) {
      for (final item in rawGroups) {
        if (item is! Map<String, Object?>) continue;
        final name = (item['group'] as String?)?.trim() ?? '';
        final rule = (item['rule'] as String?)?.trim() ?? '';
        final members = <String>[
          if (item['members'] is List)
            for (final m in item['members']! as List)
              if (m is String && m.trim().isNotEmpty) m.trim(),
        ];
        if (name.isNotEmpty) {
          structureGroups.add(
            VocabRuleGroup(name: name, members: members, rule: rule),
          );
        }
      }
    }

    final romanceRules = _readNamedRules(map['romance_rules']);
    final crossLayerRules = _readNamedRules(map['cross_layer_rules']);

    final featureWords = <String, List<String>>{};
    final rawFeatures = map['feature_words'];
    if (rawFeatures is Map<String, Object?>) {
      for (final e in rawFeatures.entries) {
        if (e.value is! List) continue;
        final words = <String>[
          for (final w in e.value! as List)
            if (w is String && w.trim().isNotEmpty) w.trim(),
        ];
        if (words.isNotEmpty) featureWords[e.key.trim()] = words;
      }
    }

    var adultSkipLayers = const {'structure', 'romance'};
    var adultNote = '';
    final rawAdult = map['adult_rules'];
    if (rawAdult is Map<String, Object?>) {
      if (rawAdult['skip_layers'] is List) {
        adultSkipLayers = {
          for (final s in rawAdult['skip_layers']! as List)
            if (s is String && s.trim().isNotEmpty) s.trim(),
        };
      }
      adultNote = (rawAdult['note'] as String?)?.trim() ?? '';
    }

    final deprecated = <VocabDeprecatedDef>[];
    final rawDep = map['deprecated'];
    if (rawDep is List) {
      for (final item in rawDep) {
        if (item is! Map<String, Object?>) continue;
        final name = (item['name'] as String?)?.trim() ?? '';
        if (name.isEmpty) continue;
        deprecated.add(VocabDeprecatedDef(
          code: (item['code'] as String?)?.trim() ?? '',
          name: name,
          movedTo: (item['moved_to'] as String?)?.trim(),
        ));
      }
    }

    return VocabData(
      version: version,
      description: description,
      entries: entries,
      limits: limits,
      sampling: sampling,
      l1ToGenres: l1ToGenres,
      genreToL1: genreToL1,
      codeToName: codeToName,
      structureGroups: structureGroups,
      romanceRules: romanceRules,
      crossLayerRules: crossLayerRules,
      featureWords: featureWords,
      adultSkipLayers: adultSkipLayers,
      adultNote: adultNote,
      deprecated: deprecated,
    );
  }

  static int _readInt(Object? v, int fallback) =>
      v is num ? v.toInt() : fallback;

  static double _readDouble(Object? v, double fallback) =>
      v is num ? v.toDouble() : fallback;

  static List<VocabNamedRule> _readNamedRules(Object? raw) {
    final out = <VocabNamedRule>[];
    if (raw is! List) return out;
    for (final item in raw) {
      if (item is! Map<String, Object?>) continue;
      final name = (item['name'] as String?)?.trim() ?? '';
      final rule = (item['rule'] as String?)?.trim() ?? '';
      if (name.isNotEmpty) out.add(VocabNamedRule(name: name, rule: rule));
    }
    return out;
  }

  /// 若当前库尚未同步该版本词表，则幂等补齐所有缺失条目（不删除用户已有手动标签）。
  /// 返回本次实际新增条数。
  static Future<int> syncIfNeeded(AppDatabase db, String jsonSource) =>
      syncVocabIfNeeded(db, parse(jsonSource));

  /// 使用已解析的 [VocabData] 同步到数据库，避免启动时重复解析 JSON。
  static Future<int> syncVocabIfNeeded(AppDatabase db, VocabData vocab) async {
    final current = await (db.select(db.settings)
          ..where((t) => t.key.equals(settingSyncedVersionKey)))
        .getSingleOrNull();
    if (current?.value == vocab.version) {
      final anyTag = await (db.select(db.tags)..limit(1)).get();
      if (anyTag.isNotEmpty) return 0;
    }

    final beforeCount = (await db.select(db.tags).get()).length;
    await db.transaction(() async {
      for (final entry in vocab.entries) {
        await db.into(db.tags).insert(
              TagsCompanion.insert(
                name: entry.name,
                layer: entry.layer,
                vocabVersion: vocab.version,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
      await db.into(db.settings).insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: settingSyncedVersionKey,
              value: vocab.version,
            ),
          );
    });
    final afterCount = (await db.select(db.tags).get()).length;
    return (afterCount - beforeCount).clamp(0, vocab.entries.length);
  }
}
