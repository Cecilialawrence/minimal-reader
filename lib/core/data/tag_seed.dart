import 'package:drift/drift.dart';

import 'database.dart';

/// 离线/精简预设标签种子。
///
/// 层级统一使用英文枚举名，与 `assets/vocab/net-novel.zh.json` v1.4 及
/// `database.dart` schema v3 保持一致，避免与后续词表同步产生重复标签。
const List<({String name, String layer})> seedTags = [
  (name: '升级流', layer: 'structure'),
  (name: '系统流', layer: 'structure'),
  (name: '无敌流', layer: 'structure'),
  (name: '无女主', layer: 'romance'),
  (name: '单女主', layer: 'romance'),
  (name: '热血', layer: 'structure'),
  (name: '轻松', layer: 'structure'),
  (name: '慢热', layer: 'structure'),
];

const List<String> seedTagNames = [
  '升级流',
  '系统流',
  '无敌流',
  '无女主',
  '单女主',
  '热血',
  '轻松',
  '慢热',
];

/// 标签表为空时写入种子标签；已有标签则跳过（幂等）。
/// 返回本次写入的数量。
Future<int> seedTagsIfEmpty(AppDatabase db) async {
  final existing = await (db.select(db.tags)..limit(1)).get();
  if (existing.isNotEmpty) return 0;
  for (final tag in seedTags) {
    await db.into(db.tags).insert(
          TagsCompanion.insert(
            name: tag.name,
            layer: tag.layer,
            vocabVersion: 'seed-v2',
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
  return seedTags.length;
}
