import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/data/tag_seed.dart';
import 'package:minimal_reader/core/data/tag_service.dart';
import 'package:minimal_reader/core/data/vocab_loader.dart';

void main() {
  test('首次启动写入种子标签（英文层级），第二次不再重复写', () async {
    final db = AppDatabase.memory();
    final first = await seedTagsIfEmpty(db);
    expect(first, seedTagNames.length);

    final second = await seedTagsIfEmpty(db);
    expect(second, 0);

    final tags = await TagService.allTags(db);
    expect(tags.map((t) => t.name), containsAll(['升级流', '系统流', '无女主']));
    expect(tags, hasLength(seedTagNames.length));
    expect(tags.every((t) => ['l1', 'genre', 'structure', 'romance'].contains(t.layer)), isTrue);
    await db.close();
  });

  test('VocabLoader 幂等加载冻结词表 net-novel.zh.json v1.5（61 项）', () async {
    final jsonText =
        await File('assets/vocab/net-novel.zh.json').readAsString();
    final db = AppDatabase.memory();

    final added = await VocabLoader.syncIfNeeded(db, jsonText);
    expect(added, 61, reason: '11 l1 + 29 genre + 16 structure + 5 romance = 61');

    final second = await VocabLoader.syncIfNeeded(db, jsonText);
    expect(second, 0, reason: '同版本重复同步应直接跳过');
    await db.close();

    // 先写旧种子再同步词表：升级流/系统流/无敌流/单女主不应产生重复标签
    final db2 = AppDatabase.memory();
    await seedTagsIfEmpty(db2);
    await VocabLoader.syncIfNeeded(db2, jsonText);
    final upgradeTags = (await TagService.allTags(db2))
        .where((t) => t.name == '升级流')
        .toList();
    expect(upgradeTags, hasLength(1));
    expect(upgradeTags.single.layer, 'structure');

    await db2.close();
  });

  test('VocabLoader.parse 完整解析 v1.5 层级映射、编号、特征词与规则', () async {
    final jsonText =
        await File('assets/vocab/net-novel.zh.json').readAsString();
    final vocab = VocabLoader.parse(jsonText);
    expect(vocab.version, '1.5');
    expect(vocab.l1ToGenres['修真仙侠'], containsAll(['仙侠修仙', '神话洪荒', '武侠']));
    expect(vocab.l1ToGenres['二次元综漫'], contains('日轻'));
    expect(vocab.genreToL1['日轻'], '二次元综漫');
    expect(vocab.codeToName['G19'], '日轻');
    expect(vocab.genreToL1['仙侠修仙'], '修真仙侠');
    expect(vocab.codeToName['AG05'], '成人同人');
    expect(vocab.codeToName['S01'], '升级流');
    expect(vocab.featureWords, hasLength(14));
    expect(vocab.structureGroups, hasLength(3));
    expect(vocab.romanceRules, hasLength(5));
    expect(vocab.crossLayerRules, hasLength(5));
    expect(vocab.deprecated, hasLength(6));
    expect(vocab.sampling.headChars, 1500);
    expect(vocab.sampling.featureScanMaxChars, 3000000);
  });
}
