import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:enough_convert/gbk.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/book_filter.dart';
import 'package:minimal_reader/core/data/database.dart';
import 'package:minimal_reader/core/import/book_importer.dart';
import 'package:minimal_reader/core/import/file_name_parser.dart';
import 'package:minimal_reader/core/import/file_source.dart';
import 'package:minimal_reader/core/parser/encoding_detector.dart';
import 'package:minimal_reader/core/utils/text_cleaner.dart';
import 'package:minimal_reader/platform/book_text_loader.dart';

class FakeFileSource implements FileSource {
  FakeFileSource(this.files);

  final Map<String, Uint8List> files;
  final Map<String, DateTime> modifiedAt = {};
  int readCount = 0;

  @override
  Future<List<SourceFile>> list() async => [
        for (final e in files.entries)
          SourceFile(
            displayPath: e.key,
            sizeBytes: e.value.length,
            modified: modifiedAt[e.key] ?? DateTime(2026, 11, 1),
          ),
      ];

  @override
  Future<Uint8List> readBytes(SourceFile file) async {
    readCount++;
    return files[file.displayPath]!;
  }
}

String buildNovel({int chapters = 3, String prefix = '', String lineSep = '\n'}) {
  final buffer = StringBuffer(prefix);
  for (var i = 1; i <= chapters; i++) {
    buffer
      ..write('第$i章 测试章节标题$i')
      ..write(lineSep)
      ..write('这里是第 $i 章的正文内容，主角继续往前走，' * 20)
      ..write(lineSep);
  }
  return buffer.toString();
}

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.memory());
  tearDown(() => db.close());

  Future<List<Chapter>> readChapters(int bookId) async {
    final rows = await db.select(db.chapters).get();
    final owned = rows.where((c) => c.bookId == bookId).toList()
      ..sort((a, b) => a.idx.compareTo(b.idx));
    return owned;
  }

  test('导入 UTF-8：书籍与章节入库，indexVersion=2，char 与 byte 区间均准确', () async {
    final text = buildNovel();
    final raw = Uint8List.fromList(utf8.encode(text));
    final source = FakeFileSource({'/books/测试书 作者：某甲.txt': raw});

    final report = await BookImporter(db).importFrom(source);
    expect(report.addedCount, 1);

    final book = await db.select(db.books).getSingle();
    expect(book.title, '测试书');
    expect(book.author, '某甲');
    expect(book.chapterCount, 3);
    expect(book.encoding, 'utf-8');
    expect(book.indexVersion, 2);
    expect(book.contentHash, isNotNull);

    final chapters = await readChapters(book.id);
    final cleanup = TextCleaner.clean(EncodingDetector.detect(raw).text);
    for (var i = 0; i < chapters.length; i++) {
      final slice =
          cleanup.substring(chapters[i].charStart, chapters[i].charEnd);
      expect(slice.startsWith('第${i + 1}章'), isTrue);
      final rawSlice =
          utf8.decode(raw.sublist(chapters[i].byteStart, chapters[i].byteEnd));
      expect(rawSlice.startsWith('第${i + 1}章'), isTrue);
    }
  });

  test('含 BOM + 水印行 + CRLF 的文件：byteStart/byteEnd 指向真实源文件位置且可按章懒加载',
      () async {
    final body = buildNovel(
      chapters: 3,
      prefix: 'Download From: www.soushu2035.com\r\n'
          '本文件来自尚香书苑，仅供交流学习使用。\r\n\r\n\r\n',
      lineSep: '\r\n',
    );
    final raw = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(body)]);
    final dir = await Directory.systemTemp.createTemp('lazy_chapter_test');
    try {
      final file = File('${dir.path}${Platform.pathSeparator}bom.txt')
        ..writeAsBytesSync(raw);
      final report = await BookImporter(db).importFrom(
        FakeFileSource({file.path: raw}),
      );
      expect(report.addedCount, 1);

      final book = (await BookQueries.books(db)).single;
      final chapters = await readChapters(book.id);
      expect(chapters.length, 3);
      // 跳过 3 字节 BOM 以及开头的 2 行水印和空行，直接落在「第1章」首字节
      expect(chapters.first.byteStart, greaterThan(3));
      expect(
        utf8.decode(raw.sublist(chapters.first.byteStart, chapters.first.byteEnd)),
        startsWith('第1章'),
      );

      for (var i = 0; i < chapters.length; i++) {
        final chapterText = await loadChapterText(book, chapters[i]);
        expect(chapterText.trimLeft().startsWith('第${i + 1}章'), isTrue,
            reason: '第 ${i + 1} 章按字节区间读取错位：$chapterText');
        expect(chapterText, isNot(contains('soushu2035')));
        expect(chapterText, isNot(contains('\r')));
      }
    } finally {
      await dir.delete(recursive: true);
    }
  });

  test('同一内容换文件名再导入：书库仅显示 1 本，写入 duplicate_links，且复扫不重读重复文件',
      () async {
    final bytes = Uint8List.fromList(utf8.encode(buildNovel()));
    final source = FakeFileSource({'/books/A.txt': bytes, '/books/B.txt': bytes});

    final first = await BookImporter(db).importFrom(source);
    expect(first.addedCount, 1);
    expect(first.count(ImportStatus.duplicate), 1);

    final visible = await BookQueries.books(db);
    expect(visible.length, 1, reason: '书库列表只应显示 1 本主记录');

    final links = await db.select(db.duplicateLinks).get();
    expect(links.length, 1);
    expect(links.single.confirmed, 1);
    expect(links.single.matchType, 'hash');

    final readsAfterFirst = source.readCount;
    final second = await BookImporter(db).importFrom(source);
    expect(second.count(ImportStatus.unchanged), 2);
    expect(source.readCount, readsAfterFirst,
        reason: '已记录的重复副本在复扫时不应被重复读盘');
  });

  test('不同水印但清洗后正文一致：不自动合并，写入待确认 duplicate_links(confirmed=0)', () async {
    final a = Uint8List.fromList(utf8.encode(buildNovel(
      prefix: 'www.soushu2035.com\n',
    )));
    final b = Uint8List.fromList(utf8.encode(buildNovel(
      prefix: 'www.example-site.net\n',
    )));
    final report = await BookImporter(db)
        .importFrom(FakeFileSource({'/books/A.txt': a, '/books/B.txt': b}));
    expect(report.addedCount, 2, reason: '弱证据不得自动合并，避免误杀');
    expect((await BookQueries.books(db)).length, 2);

    final links = await db.select(db.duplicateLinks).get();
    expect(links.length, 1);
    expect(links.single.confirmed, 0);
    expect(links.single.matchType, 'text_hash');
  });

  test('增量扫描：标识+大小+修改时间不变 → unchanged，且完全不读文件', () async {
    final source = FakeFileSource({
      '/books/A.txt': Uint8List.fromList(utf8.encode(buildNovel())),
    });
    await BookImporter(db).importFrom(source);
    final readsAfterFirst = source.readCount;

    final report = await BookImporter(db).importFrom(source);
    expect(report.count(ImportStatus.unchanged), 1);
    expect(source.readCount, readsAfterFirst);
  });

  test('文件 mtime 变化但内容未变 → 判 duplicate 且刷新 mtime，再扫即 unchanged', () async {
    final source = FakeFileSource({
      '/books/A.txt': Uint8List.fromList(utf8.encode(buildNovel())),
    });
    await BookImporter(db).importFrom(source);
    source.modifiedAt['/books/A.txt'] = DateTime(2026, 11, 2);

    final report = await BookImporter(db).importFrom(source);
    expect(report.count(ImportStatus.duplicate), 1);
    expect((await BookQueries.books(db)).length, 1);

    final reads = source.readCount;
    final third = await BookImporter(db).importFrom(source);
    expect(third.count(ImportStatus.unchanged), 1);
    expect(source.readCount, reads);
  });

  test('同路径文件被原地修改（内容变化）→ 原地更新而非新建重复书', () async {
    final source = FakeFileSource({
      '/books/A.txt': Uint8List.fromList(utf8.encode(buildNovel(chapters: 2))),
    });
    await BookImporter(db).importFrom(source);
    final originalId = (await BookQueries.books(db)).single.id;

    source.files['/books/A.txt'] =
        Uint8List.fromList(utf8.encode(buildNovel(chapters: 4)));
    source.modifiedAt['/books/A.txt'] = DateTime(2026, 11, 5);

    final report = await BookImporter(db).importFrom(source);
    expect(report.addedCount, 1);

    final books = await db.select(db.books).get();
    expect(books.length, 1, reason: '原地修改不应产生两条 Book 记录');
    expect(books.single.id, originalId);
    expect(books.single.chapterCount, 4);
    expect((await readChapters(originalId)).length, 4);
  });

  test('GB18030 文件：字节区间按 GBK 真实编码换算，且可直接按字节切片解码', () async {
    final textPrefix = buildNovel(chapters: 2);
    final gbkBytes = Uint8List.fromList(gbk.encode(textPrefix));
    final source = FakeFileSource({'D:/books/GBK书.txt': gbkBytes});

    final report = await BookImporter(db).importFrom(source);
    expect(report.addedCount, 1);

    final book = await db.select(db.books).getSingle();
    expect(book.encoding, 'gb18030');

    final chapters = await readChapters(book.id);
    for (final c in chapters) {
      final decoded = gbk.decode(gbkBytes.sublist(c.byteStart, c.byteEnd));
      expect(decoded.startsWith('第${c.idx + 1}章'), isTrue);
      expect(c.byteStart, lessThanOrEqualTo(gbkBytes.length));
    }
  });

  test('非 txt 文件 → unsupported，且不影响同批其他文件', () async {
    final source = FakeFileSource({
      '/books/a.epub': Uint8List.fromList([1, 2, 3, 4]),
      '/books/b.txt': Uint8List.fromList(utf8.encode(buildNovel(chapters: 2))),
    });

    final report = await BookImporter(db).importFrom(source);
    expect(report.count(ImportStatus.unsupported), 1);
    expect(report.addedCount, 1);
  });

  test('空文件与纯空白文件 → 必须判 failed 且不入库，同时不打断整批（AC-07）', () async {
    final source = FakeFileSource({
      '/books/empty.txt': Uint8List(0),
      '/books/blank.txt': Uint8List.fromList(utf8.encode('   \r\n\t  ')),
      '/books/good.txt':
          Uint8List.fromList(utf8.encode(buildNovel(chapters: 2))),
    });

    final report = await BookImporter(db).importFrom(source);
    expect(report.total, 3);
    expect(report.count(ImportStatus.failed), 2,
        reason: '空文件与纯空白文件绝不能被当成 added 入库');
    expect(report.addedCount, 1);
    expect((await db.select(db.books).get()).length, 1);
  });

  test('多核并发批量导入：结果顺序稳定、同批重复去重、复扫全跳过', () async {
    final dupBytes = Uint8List.fromList(utf8.encode(buildNovel(chapters: 2)));
    final files = <String, Uint8List>{
      for (var i = 1; i <= 6; i++)
        '/books/book_$i.txt': Uint8List.fromList(
          utf8.encode(buildNovel(chapters: 2, prefix: '第$i本独特内容\n')),
        ),
      '/books/dup_a.txt': dupBytes,
      '/books/dup_b.txt': dupBytes,
    };
    final source = FakeFileSource(files);

    final progress = <int>[];
    final first = await BookImporter(db, concurrency: 3).importFrom(
      source,
      onProgress: (done, total) => progress.add(done),
    );
    expect(first.total, 8);
    expect(first.addedCount, 7);
    expect(first.count(ImportStatus.duplicate), 1);
    expect(progress, [1, 2, 3, 4, 5, 6, 7, 8]);
    expect(first.items.first.displayPath, '/books/book_1.txt');
    expect(first.items.last.displayPath, '/books/dup_b.txt');

    // 二次复扫：全部 O(1) 跳过，零重复读盘
    final second = await BookImporter(db, concurrency: 3).importFrom(source);
    expect(second.count(ImportStatus.unchanged), 8);
    expect(second.addedCount, 0);
  });

  group('文件名解析（真实样本）', () {
    test('站点水印 + 书名号 + 作者 + 站点方括号', () {
      final r = FileNameParser.parse(
          'soushu2025.com@《斗破面具人》全本 作者：做只大灰狼[搜书吧].txt');
      expect(r.title, '斗破面具人');
      expect(r.author, '做只大灰狼');
    });

    test('书名号 + 进度标注 + 作者', () {
      final r = FileNameParser.parse('《柯南里的不柯学侦探》1-1514 作者：霞空.txt');
      expect(r.title, '柯南里的不柯学侦探');
      expect(r.author, '霞空');
    });

    test('无作者：书名里的标点不能被误删', () {
      final r = FileNameParser.parse('凡人：截胡辛如音，复制万物！(1-123).txt');
      expect(r.title, '凡人：截胡辛如音，复制万物！');
      expect(r.author, isNull);
    });

    test('纯标题：感叹号结尾保持原样', () {
      final r = FileNameParser.parse('高中生！长生仙族系统什么鬼！.txt');
      expect(r.title, '高中生！长生仙族系统什么鬼！');
      expect(r.author, isNull);
    });
  });
}
