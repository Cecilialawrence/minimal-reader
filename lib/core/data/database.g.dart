// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $BooksTable extends Books with TableInfo<$BooksTable, Book> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BooksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
      'author', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _filePathMeta =
      const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
      'file_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fileUriMeta =
      const VerificationMeta('fileUri');
  @override
  late final GeneratedColumn<String> fileUri = GeneratedColumn<String>(
      'file_uri', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fileHashMeta =
      const VerificationMeta('fileHash');
  @override
  late final GeneratedColumn<String> fileHash = GeneratedColumn<String>(
      'file_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contentHashMeta =
      const VerificationMeta('contentHash');
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
      'content_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _fileSizeMeta =
      const VerificationMeta('fileSize');
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
      'file_size', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
      'format', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _encodingMeta =
      const VerificationMeta('encoding');
  @override
  late final GeneratedColumn<String> encoding = GeneratedColumn<String>(
      'encoding', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _wordCountMeta =
      const VerificationMeta('wordCount');
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
      'word_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _chapterCountMeta =
      const VerificationMeta('chapterCount');
  @override
  late final GeneratedColumn<int> chapterCount = GeneratedColumn<int>(
      'chapter_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _canonicalIdMeta =
      const VerificationMeta('canonicalId');
  @override
  late final GeneratedColumn<int> canonicalId = GeneratedColumn<int>(
      'canonical_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _addedAtMeta =
      const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
      'added_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastReadAtMeta =
      const VerificationMeta('lastReadAt');
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
      'last_read_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _sourceModifiedMeta =
      const VerificationMeta('sourceModified');
  @override
  late final GeneratedColumn<DateTime> sourceModified =
      GeneratedColumn<DateTime>('source_modified', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _indexVersionMeta =
      const VerificationMeta('indexVersion');
  @override
  late final GeneratedColumn<int> indexVersion = GeneratedColumn<int>(
      'index_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _tagConfidenceMeta =
      const VerificationMeta('tagConfidence');
  @override
  late final GeneratedColumn<double> tagConfidence = GeneratedColumn<double>(
      'tag_confidence', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _tagReasonMeta =
      const VerificationMeta('tagReason');
  @override
  late final GeneratedColumn<String> tagReason = GeneratedColumn<String>(
      'tag_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagVocabVersionMeta =
      const VerificationMeta('tagVocabVersion');
  @override
  late final GeneratedColumn<String> tagVocabVersion = GeneratedColumn<String>(
      'tag_vocab_version', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagReviewPendingMeta =
      const VerificationMeta('tagReviewPending');
  @override
  late final GeneratedColumn<bool> tagReviewPending = GeneratedColumn<bool>(
      'tag_review_pending', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("tag_review_pending" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        author,
        filePath,
        fileUri,
        fileHash,
        contentHash,
        fileSize,
        format,
        encoding,
        wordCount,
        chapterCount,
        canonicalId,
        addedAt,
        lastReadAt,
        sourceModified,
        indexVersion,
        tagConfidence,
        tagReason,
        tagVocabVersion,
        tagReviewPending
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'books';
  @override
  VerificationContext validateIntegrity(Insertable<Book> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('author')) {
      context.handle(_authorMeta,
          author.isAcceptableOrUnknown(data['author']!, _authorMeta));
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta,
          filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_uri')) {
      context.handle(_fileUriMeta,
          fileUri.isAcceptableOrUnknown(data['file_uri']!, _fileUriMeta));
    }
    if (data.containsKey('file_hash')) {
      context.handle(_fileHashMeta,
          fileHash.isAcceptableOrUnknown(data['file_hash']!, _fileHashMeta));
    } else if (isInserting) {
      context.missing(_fileHashMeta);
    }
    if (data.containsKey('content_hash')) {
      context.handle(
          _contentHashMeta,
          contentHash.isAcceptableOrUnknown(
              data['content_hash']!, _contentHashMeta));
    }
    if (data.containsKey('file_size')) {
      context.handle(_fileSizeMeta,
          fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta));
    } else if (isInserting) {
      context.missing(_fileSizeMeta);
    }
    if (data.containsKey('format')) {
      context.handle(_formatMeta,
          format.isAcceptableOrUnknown(data['format']!, _formatMeta));
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('encoding')) {
      context.handle(_encodingMeta,
          encoding.isAcceptableOrUnknown(data['encoding']!, _encodingMeta));
    } else if (isInserting) {
      context.missing(_encodingMeta);
    }
    if (data.containsKey('word_count')) {
      context.handle(_wordCountMeta,
          wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta));
    }
    if (data.containsKey('chapter_count')) {
      context.handle(
          _chapterCountMeta,
          chapterCount.isAcceptableOrUnknown(
              data['chapter_count']!, _chapterCountMeta));
    }
    if (data.containsKey('canonical_id')) {
      context.handle(
          _canonicalIdMeta,
          canonicalId.isAcceptableOrUnknown(
              data['canonical_id']!, _canonicalIdMeta));
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta,
          addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
          _lastReadAtMeta,
          lastReadAt.isAcceptableOrUnknown(
              data['last_read_at']!, _lastReadAtMeta));
    }
    if (data.containsKey('source_modified')) {
      context.handle(
          _sourceModifiedMeta,
          sourceModified.isAcceptableOrUnknown(
              data['source_modified']!, _sourceModifiedMeta));
    }
    if (data.containsKey('index_version')) {
      context.handle(
          _indexVersionMeta,
          indexVersion.isAcceptableOrUnknown(
              data['index_version']!, _indexVersionMeta));
    }
    if (data.containsKey('tag_confidence')) {
      context.handle(
          _tagConfidenceMeta,
          tagConfidence.isAcceptableOrUnknown(
              data['tag_confidence']!, _tagConfidenceMeta));
    }
    if (data.containsKey('tag_reason')) {
      context.handle(_tagReasonMeta,
          tagReason.isAcceptableOrUnknown(data['tag_reason']!, _tagReasonMeta));
    }
    if (data.containsKey('tag_vocab_version')) {
      context.handle(
          _tagVocabVersionMeta,
          tagVocabVersion.isAcceptableOrUnknown(
              data['tag_vocab_version']!, _tagVocabVersionMeta));
    }
    if (data.containsKey('tag_review_pending')) {
      context.handle(
          _tagReviewPendingMeta,
          tagReviewPending.isAcceptableOrUnknown(
              data['tag_review_pending']!, _tagReviewPendingMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Book map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Book(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      author: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}author']),
      filePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      fileUri: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_uri']),
      fileHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_hash'])!,
      contentHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content_hash']),
      fileSize: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}file_size'])!,
      format: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}format'])!,
      encoding: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}encoding'])!,
      wordCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}word_count'])!,
      chapterCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_count'])!,
      canonicalId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}canonical_id']),
      addedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}added_at'])!,
      lastReadAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_read_at']),
      sourceModified: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}source_modified']),
      indexVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}index_version'])!,
      tagConfidence: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}tag_confidence']),
      tagReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tag_reason']),
      tagVocabVersion: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}tag_vocab_version']),
      tagReviewPending: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}tag_review_pending'])!,
    );
  }

  @override
  $BooksTable createAlias(String alias) {
    return $BooksTable(attachedDatabase, alias);
  }
}

class Book extends DataClass implements Insertable<Book> {
  final int id;
  final String title;
  final String? author;
  final String filePath;
  final String? fileUri;
  final String fileHash;

  /// 清洗后正文的 SHA-256，用于「同书不同水印/编码」的疑似重复判定。
  final String? contentHash;
  final int fileSize;
  final String format;
  final String encoding;
  final int wordCount;
  final int chapterCount;

  /// 去重后的主记录 id；null 表示自身即主记录。
  final int? canonicalId;
  final DateTime addedAt;
  final DateTime? lastReadAt;

  /// 源文件最后修改时间，用于增量扫描：同 uri + 同 size + 同 mtime 视为未变，跳过重读。
  final DateTime? sourceModified;

  /// 章节偏移索引版本：
  /// - 1：旧版（`byteStart/byteEnd` 基于清洗后文本推算，不可直接 seek 源文件）
  /// - 2：新版（`byteStart/byteEnd` 为源文件真实字节区间，支持按章 seek 懒加载）
  final int indexVersion;

  /// AI 最近一次打标的整体置信度（0~1）；未打标或纯手动为 null。
  final double? tagConfidence;

  /// AI 最近一次打标的一句话依据，供待确认队列与打标面板展示。
  final String? tagReason;

  /// AI 最近一次打标使用的受控词表版本（如 `1.4`）。
  final String? tagVocabVersion;

  /// 是否需要人工复核（低置信度 < 0.6、丢弃词表外标签或层级/互斥冲突）。
  final bool tagReviewPending;
  const Book(
      {required this.id,
      required this.title,
      this.author,
      required this.filePath,
      this.fileUri,
      required this.fileHash,
      this.contentHash,
      required this.fileSize,
      required this.format,
      required this.encoding,
      required this.wordCount,
      required this.chapterCount,
      this.canonicalId,
      required this.addedAt,
      this.lastReadAt,
      this.sourceModified,
      required this.indexVersion,
      this.tagConfidence,
      this.tagReason,
      this.tagVocabVersion,
      required this.tagReviewPending});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    map['file_path'] = Variable<String>(filePath);
    if (!nullToAbsent || fileUri != null) {
      map['file_uri'] = Variable<String>(fileUri);
    }
    map['file_hash'] = Variable<String>(fileHash);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    map['file_size'] = Variable<int>(fileSize);
    map['format'] = Variable<String>(format);
    map['encoding'] = Variable<String>(encoding);
    map['word_count'] = Variable<int>(wordCount);
    map['chapter_count'] = Variable<int>(chapterCount);
    if (!nullToAbsent || canonicalId != null) {
      map['canonical_id'] = Variable<int>(canonicalId);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || lastReadAt != null) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt);
    }
    if (!nullToAbsent || sourceModified != null) {
      map['source_modified'] = Variable<DateTime>(sourceModified);
    }
    map['index_version'] = Variable<int>(indexVersion);
    if (!nullToAbsent || tagConfidence != null) {
      map['tag_confidence'] = Variable<double>(tagConfidence);
    }
    if (!nullToAbsent || tagReason != null) {
      map['tag_reason'] = Variable<String>(tagReason);
    }
    if (!nullToAbsent || tagVocabVersion != null) {
      map['tag_vocab_version'] = Variable<String>(tagVocabVersion);
    }
    map['tag_review_pending'] = Variable<bool>(tagReviewPending);
    return map;
  }

  BooksCompanion toCompanion(bool nullToAbsent) {
    return BooksCompanion(
      id: Value(id),
      title: Value(title),
      author:
          author == null && nullToAbsent ? const Value.absent() : Value(author),
      filePath: Value(filePath),
      fileUri: fileUri == null && nullToAbsent
          ? const Value.absent()
          : Value(fileUri),
      fileHash: Value(fileHash),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
      fileSize: Value(fileSize),
      format: Value(format),
      encoding: Value(encoding),
      wordCount: Value(wordCount),
      chapterCount: Value(chapterCount),
      canonicalId: canonicalId == null && nullToAbsent
          ? const Value.absent()
          : Value(canonicalId),
      addedAt: Value(addedAt),
      lastReadAt: lastReadAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReadAt),
      sourceModified: sourceModified == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceModified),
      indexVersion: Value(indexVersion),
      tagConfidence: tagConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(tagConfidence),
      tagReason: tagReason == null && nullToAbsent
          ? const Value.absent()
          : Value(tagReason),
      tagVocabVersion: tagVocabVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(tagVocabVersion),
      tagReviewPending: Value(tagReviewPending),
    );
  }

  factory Book.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Book(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      author: serializer.fromJson<String?>(json['author']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileUri: serializer.fromJson<String?>(json['fileUri']),
      fileHash: serializer.fromJson<String>(json['fileHash']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      format: serializer.fromJson<String>(json['format']),
      encoding: serializer.fromJson<String>(json['encoding']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
      chapterCount: serializer.fromJson<int>(json['chapterCount']),
      canonicalId: serializer.fromJson<int?>(json['canonicalId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      lastReadAt: serializer.fromJson<DateTime?>(json['lastReadAt']),
      sourceModified: serializer.fromJson<DateTime?>(json['sourceModified']),
      indexVersion: serializer.fromJson<int>(json['indexVersion']),
      tagConfidence: serializer.fromJson<double?>(json['tagConfidence']),
      tagReason: serializer.fromJson<String?>(json['tagReason']),
      tagVocabVersion: serializer.fromJson<String?>(json['tagVocabVersion']),
      tagReviewPending: serializer.fromJson<bool>(json['tagReviewPending']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'author': serializer.toJson<String?>(author),
      'filePath': serializer.toJson<String>(filePath),
      'fileUri': serializer.toJson<String?>(fileUri),
      'fileHash': serializer.toJson<String>(fileHash),
      'contentHash': serializer.toJson<String?>(contentHash),
      'fileSize': serializer.toJson<int>(fileSize),
      'format': serializer.toJson<String>(format),
      'encoding': serializer.toJson<String>(encoding),
      'wordCount': serializer.toJson<int>(wordCount),
      'chapterCount': serializer.toJson<int>(chapterCount),
      'canonicalId': serializer.toJson<int?>(canonicalId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'lastReadAt': serializer.toJson<DateTime?>(lastReadAt),
      'sourceModified': serializer.toJson<DateTime?>(sourceModified),
      'indexVersion': serializer.toJson<int>(indexVersion),
      'tagConfidence': serializer.toJson<double?>(tagConfidence),
      'tagReason': serializer.toJson<String?>(tagReason),
      'tagVocabVersion': serializer.toJson<String?>(tagVocabVersion),
      'tagReviewPending': serializer.toJson<bool>(tagReviewPending),
    };
  }

  Book copyWith(
          {int? id,
          String? title,
          Value<String?> author = const Value.absent(),
          String? filePath,
          Value<String?> fileUri = const Value.absent(),
          String? fileHash,
          Value<String?> contentHash = const Value.absent(),
          int? fileSize,
          String? format,
          String? encoding,
          int? wordCount,
          int? chapterCount,
          Value<int?> canonicalId = const Value.absent(),
          DateTime? addedAt,
          Value<DateTime?> lastReadAt = const Value.absent(),
          Value<DateTime?> sourceModified = const Value.absent(),
          int? indexVersion,
          Value<double?> tagConfidence = const Value.absent(),
          Value<String?> tagReason = const Value.absent(),
          Value<String?> tagVocabVersion = const Value.absent(),
          bool? tagReviewPending}) =>
      Book(
        id: id ?? this.id,
        title: title ?? this.title,
        author: author.present ? author.value : this.author,
        filePath: filePath ?? this.filePath,
        fileUri: fileUri.present ? fileUri.value : this.fileUri,
        fileHash: fileHash ?? this.fileHash,
        contentHash: contentHash.present ? contentHash.value : this.contentHash,
        fileSize: fileSize ?? this.fileSize,
        format: format ?? this.format,
        encoding: encoding ?? this.encoding,
        wordCount: wordCount ?? this.wordCount,
        chapterCount: chapterCount ?? this.chapterCount,
        canonicalId: canonicalId.present ? canonicalId.value : this.canonicalId,
        addedAt: addedAt ?? this.addedAt,
        lastReadAt: lastReadAt.present ? lastReadAt.value : this.lastReadAt,
        sourceModified:
            sourceModified.present ? sourceModified.value : this.sourceModified,
        indexVersion: indexVersion ?? this.indexVersion,
        tagConfidence:
            tagConfidence.present ? tagConfidence.value : this.tagConfidence,
        tagReason: tagReason.present ? tagReason.value : this.tagReason,
        tagVocabVersion: tagVocabVersion.present
            ? tagVocabVersion.value
            : this.tagVocabVersion,
        tagReviewPending: tagReviewPending ?? this.tagReviewPending,
      );
  Book copyWithCompanion(BooksCompanion data) {
    return Book(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      author: data.author.present ? data.author.value : this.author,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileUri: data.fileUri.present ? data.fileUri.value : this.fileUri,
      fileHash: data.fileHash.present ? data.fileHash.value : this.fileHash,
      contentHash:
          data.contentHash.present ? data.contentHash.value : this.contentHash,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      format: data.format.present ? data.format.value : this.format,
      encoding: data.encoding.present ? data.encoding.value : this.encoding,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
      chapterCount: data.chapterCount.present
          ? data.chapterCount.value
          : this.chapterCount,
      canonicalId:
          data.canonicalId.present ? data.canonicalId.value : this.canonicalId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastReadAt:
          data.lastReadAt.present ? data.lastReadAt.value : this.lastReadAt,
      sourceModified: data.sourceModified.present
          ? data.sourceModified.value
          : this.sourceModified,
      indexVersion: data.indexVersion.present
          ? data.indexVersion.value
          : this.indexVersion,
      tagConfidence: data.tagConfidence.present
          ? data.tagConfidence.value
          : this.tagConfidence,
      tagReason: data.tagReason.present ? data.tagReason.value : this.tagReason,
      tagVocabVersion: data.tagVocabVersion.present
          ? data.tagVocabVersion.value
          : this.tagVocabVersion,
      tagReviewPending: data.tagReviewPending.present
          ? data.tagReviewPending.value
          : this.tagReviewPending,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Book(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('filePath: $filePath, ')
          ..write('fileUri: $fileUri, ')
          ..write('fileHash: $fileHash, ')
          ..write('contentHash: $contentHash, ')
          ..write('fileSize: $fileSize, ')
          ..write('format: $format, ')
          ..write('encoding: $encoding, ')
          ..write('wordCount: $wordCount, ')
          ..write('chapterCount: $chapterCount, ')
          ..write('canonicalId: $canonicalId, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('sourceModified: $sourceModified, ')
          ..write('indexVersion: $indexVersion, ')
          ..write('tagConfidence: $tagConfidence, ')
          ..write('tagReason: $tagReason, ')
          ..write('tagVocabVersion: $tagVocabVersion, ')
          ..write('tagReviewPending: $tagReviewPending')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        title,
        author,
        filePath,
        fileUri,
        fileHash,
        contentHash,
        fileSize,
        format,
        encoding,
        wordCount,
        chapterCount,
        canonicalId,
        addedAt,
        lastReadAt,
        sourceModified,
        indexVersion,
        tagConfidence,
        tagReason,
        tagVocabVersion,
        tagReviewPending
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Book &&
          other.id == this.id &&
          other.title == this.title &&
          other.author == this.author &&
          other.filePath == this.filePath &&
          other.fileUri == this.fileUri &&
          other.fileHash == this.fileHash &&
          other.contentHash == this.contentHash &&
          other.fileSize == this.fileSize &&
          other.format == this.format &&
          other.encoding == this.encoding &&
          other.wordCount == this.wordCount &&
          other.chapterCount == this.chapterCount &&
          other.canonicalId == this.canonicalId &&
          other.addedAt == this.addedAt &&
          other.lastReadAt == this.lastReadAt &&
          other.sourceModified == this.sourceModified &&
          other.indexVersion == this.indexVersion &&
          other.tagConfidence == this.tagConfidence &&
          other.tagReason == this.tagReason &&
          other.tagVocabVersion == this.tagVocabVersion &&
          other.tagReviewPending == this.tagReviewPending);
}

class BooksCompanion extends UpdateCompanion<Book> {
  final Value<int> id;
  final Value<String> title;
  final Value<String?> author;
  final Value<String> filePath;
  final Value<String?> fileUri;
  final Value<String> fileHash;
  final Value<String?> contentHash;
  final Value<int> fileSize;
  final Value<String> format;
  final Value<String> encoding;
  final Value<int> wordCount;
  final Value<int> chapterCount;
  final Value<int?> canonicalId;
  final Value<DateTime> addedAt;
  final Value<DateTime?> lastReadAt;
  final Value<DateTime?> sourceModified;
  final Value<int> indexVersion;
  final Value<double?> tagConfidence;
  final Value<String?> tagReason;
  final Value<String?> tagVocabVersion;
  final Value<bool> tagReviewPending;
  const BooksCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.author = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileUri = const Value.absent(),
    this.fileHash = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.format = const Value.absent(),
    this.encoding = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.chapterCount = const Value.absent(),
    this.canonicalId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.sourceModified = const Value.absent(),
    this.indexVersion = const Value.absent(),
    this.tagConfidence = const Value.absent(),
    this.tagReason = const Value.absent(),
    this.tagVocabVersion = const Value.absent(),
    this.tagReviewPending = const Value.absent(),
  });
  BooksCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    this.author = const Value.absent(),
    required String filePath,
    this.fileUri = const Value.absent(),
    required String fileHash,
    this.contentHash = const Value.absent(),
    required int fileSize,
    required String format,
    required String encoding,
    this.wordCount = const Value.absent(),
    this.chapterCount = const Value.absent(),
    this.canonicalId = const Value.absent(),
    required DateTime addedAt,
    this.lastReadAt = const Value.absent(),
    this.sourceModified = const Value.absent(),
    this.indexVersion = const Value.absent(),
    this.tagConfidence = const Value.absent(),
    this.tagReason = const Value.absent(),
    this.tagVocabVersion = const Value.absent(),
    this.tagReviewPending = const Value.absent(),
  })  : title = Value(title),
        filePath = Value(filePath),
        fileHash = Value(fileHash),
        fileSize = Value(fileSize),
        format = Value(format),
        encoding = Value(encoding),
        addedAt = Value(addedAt);
  static Insertable<Book> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? author,
    Expression<String>? filePath,
    Expression<String>? fileUri,
    Expression<String>? fileHash,
    Expression<String>? contentHash,
    Expression<int>? fileSize,
    Expression<String>? format,
    Expression<String>? encoding,
    Expression<int>? wordCount,
    Expression<int>? chapterCount,
    Expression<int>? canonicalId,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? lastReadAt,
    Expression<DateTime>? sourceModified,
    Expression<int>? indexVersion,
    Expression<double>? tagConfidence,
    Expression<String>? tagReason,
    Expression<String>? tagVocabVersion,
    Expression<bool>? tagReviewPending,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (author != null) 'author': author,
      if (filePath != null) 'file_path': filePath,
      if (fileUri != null) 'file_uri': fileUri,
      if (fileHash != null) 'file_hash': fileHash,
      if (contentHash != null) 'content_hash': contentHash,
      if (fileSize != null) 'file_size': fileSize,
      if (format != null) 'format': format,
      if (encoding != null) 'encoding': encoding,
      if (wordCount != null) 'word_count': wordCount,
      if (chapterCount != null) 'chapter_count': chapterCount,
      if (canonicalId != null) 'canonical_id': canonicalId,
      if (addedAt != null) 'added_at': addedAt,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (sourceModified != null) 'source_modified': sourceModified,
      if (indexVersion != null) 'index_version': indexVersion,
      if (tagConfidence != null) 'tag_confidence': tagConfidence,
      if (tagReason != null) 'tag_reason': tagReason,
      if (tagVocabVersion != null) 'tag_vocab_version': tagVocabVersion,
      if (tagReviewPending != null) 'tag_review_pending': tagReviewPending,
    });
  }

  BooksCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String?>? author,
      Value<String>? filePath,
      Value<String?>? fileUri,
      Value<String>? fileHash,
      Value<String?>? contentHash,
      Value<int>? fileSize,
      Value<String>? format,
      Value<String>? encoding,
      Value<int>? wordCount,
      Value<int>? chapterCount,
      Value<int?>? canonicalId,
      Value<DateTime>? addedAt,
      Value<DateTime?>? lastReadAt,
      Value<DateTime?>? sourceModified,
      Value<int>? indexVersion,
      Value<double?>? tagConfidence,
      Value<String?>? tagReason,
      Value<String?>? tagVocabVersion,
      Value<bool>? tagReviewPending}) {
    return BooksCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      filePath: filePath ?? this.filePath,
      fileUri: fileUri ?? this.fileUri,
      fileHash: fileHash ?? this.fileHash,
      contentHash: contentHash ?? this.contentHash,
      fileSize: fileSize ?? this.fileSize,
      format: format ?? this.format,
      encoding: encoding ?? this.encoding,
      wordCount: wordCount ?? this.wordCount,
      chapterCount: chapterCount ?? this.chapterCount,
      canonicalId: canonicalId ?? this.canonicalId,
      addedAt: addedAt ?? this.addedAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      sourceModified: sourceModified ?? this.sourceModified,
      indexVersion: indexVersion ?? this.indexVersion,
      tagConfidence: tagConfidence ?? this.tagConfidence,
      tagReason: tagReason ?? this.tagReason,
      tagVocabVersion: tagVocabVersion ?? this.tagVocabVersion,
      tagReviewPending: tagReviewPending ?? this.tagReviewPending,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileUri.present) {
      map['file_uri'] = Variable<String>(fileUri.value);
    }
    if (fileHash.present) {
      map['file_hash'] = Variable<String>(fileHash.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (encoding.present) {
      map['encoding'] = Variable<String>(encoding.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (chapterCount.present) {
      map['chapter_count'] = Variable<int>(chapterCount.value);
    }
    if (canonicalId.present) {
      map['canonical_id'] = Variable<int>(canonicalId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (sourceModified.present) {
      map['source_modified'] = Variable<DateTime>(sourceModified.value);
    }
    if (indexVersion.present) {
      map['index_version'] = Variable<int>(indexVersion.value);
    }
    if (tagConfidence.present) {
      map['tag_confidence'] = Variable<double>(tagConfidence.value);
    }
    if (tagReason.present) {
      map['tag_reason'] = Variable<String>(tagReason.value);
    }
    if (tagVocabVersion.present) {
      map['tag_vocab_version'] = Variable<String>(tagVocabVersion.value);
    }
    if (tagReviewPending.present) {
      map['tag_review_pending'] = Variable<bool>(tagReviewPending.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BooksCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('author: $author, ')
          ..write('filePath: $filePath, ')
          ..write('fileUri: $fileUri, ')
          ..write('fileHash: $fileHash, ')
          ..write('contentHash: $contentHash, ')
          ..write('fileSize: $fileSize, ')
          ..write('format: $format, ')
          ..write('encoding: $encoding, ')
          ..write('wordCount: $wordCount, ')
          ..write('chapterCount: $chapterCount, ')
          ..write('canonicalId: $canonicalId, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('sourceModified: $sourceModified, ')
          ..write('indexVersion: $indexVersion, ')
          ..write('tagConfidence: $tagConfidence, ')
          ..write('tagReason: $tagReason, ')
          ..write('tagVocabVersion: $tagVocabVersion, ')
          ..write('tagReviewPending: $tagReviewPending')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters with TableInfo<$ChaptersTable, Chapter> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _idxMeta = const VerificationMeta('idx');
  @override
  late final GeneratedColumn<int> idx = GeneratedColumn<int>(
      'idx', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _charStartMeta =
      const VerificationMeta('charStart');
  @override
  late final GeneratedColumn<int> charStart = GeneratedColumn<int>(
      'char_start', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _charEndMeta =
      const VerificationMeta('charEnd');
  @override
  late final GeneratedColumn<int> charEnd = GeneratedColumn<int>(
      'char_end', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _byteStartMeta =
      const VerificationMeta('byteStart');
  @override
  late final GeneratedColumn<int> byteStart = GeneratedColumn<int>(
      'byte_start', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _byteEndMeta =
      const VerificationMeta('byteEnd');
  @override
  late final GeneratedColumn<int> byteEnd = GeneratedColumn<int>(
      'byte_end', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, bookId, idx, title, charStart, charEnd, byteStart, byteEnd];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(Insertable<Chapter> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('idx')) {
      context.handle(
          _idxMeta, idx.isAcceptableOrUnknown(data['idx']!, _idxMeta));
    } else if (isInserting) {
      context.missing(_idxMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('char_start')) {
      context.handle(_charStartMeta,
          charStart.isAcceptableOrUnknown(data['char_start']!, _charStartMeta));
    }
    if (data.containsKey('char_end')) {
      context.handle(_charEndMeta,
          charEnd.isAcceptableOrUnknown(data['char_end']!, _charEndMeta));
    }
    if (data.containsKey('byte_start')) {
      context.handle(_byteStartMeta,
          byteStart.isAcceptableOrUnknown(data['byte_start']!, _byteStartMeta));
    } else if (isInserting) {
      context.missing(_byteStartMeta);
    }
    if (data.containsKey('byte_end')) {
      context.handle(_byteEndMeta,
          byteEnd.isAcceptableOrUnknown(data['byte_end']!, _byteEndMeta));
    } else if (isInserting) {
      context.missing(_byteEndMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {bookId, idx},
      ];
  @override
  Chapter map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Chapter(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      idx: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}idx'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      charStart: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}char_start'])!,
      charEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}char_end'])!,
      byteStart: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}byte_start'])!,
      byteEnd: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}byte_end'])!,
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class Chapter extends DataClass implements Insertable<Chapter> {
  final int id;
  final int bookId;
  final int idx;
  final String title;
  final int charStart;
  final int charEnd;
  final int byteStart;
  final int byteEnd;
  const Chapter(
      {required this.id,
      required this.bookId,
      required this.idx,
      required this.title,
      required this.charStart,
      required this.charEnd,
      required this.byteStart,
      required this.byteEnd});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['idx'] = Variable<int>(idx);
    map['title'] = Variable<String>(title);
    map['char_start'] = Variable<int>(charStart);
    map['char_end'] = Variable<int>(charEnd);
    map['byte_start'] = Variable<int>(byteStart);
    map['byte_end'] = Variable<int>(byteEnd);
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      bookId: Value(bookId),
      idx: Value(idx),
      title: Value(title),
      charStart: Value(charStart),
      charEnd: Value(charEnd),
      byteStart: Value(byteStart),
      byteEnd: Value(byteEnd),
    );
  }

  factory Chapter.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Chapter(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['bookId']),
      idx: serializer.fromJson<int>(json['idx']),
      title: serializer.fromJson<String>(json['title']),
      charStart: serializer.fromJson<int>(json['charStart']),
      charEnd: serializer.fromJson<int>(json['charEnd']),
      byteStart: serializer.fromJson<int>(json['byteStart']),
      byteEnd: serializer.fromJson<int>(json['byteEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int>(bookId),
      'idx': serializer.toJson<int>(idx),
      'title': serializer.toJson<String>(title),
      'charStart': serializer.toJson<int>(charStart),
      'charEnd': serializer.toJson<int>(charEnd),
      'byteStart': serializer.toJson<int>(byteStart),
      'byteEnd': serializer.toJson<int>(byteEnd),
    };
  }

  Chapter copyWith(
          {int? id,
          int? bookId,
          int? idx,
          String? title,
          int? charStart,
          int? charEnd,
          int? byteStart,
          int? byteEnd}) =>
      Chapter(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        idx: idx ?? this.idx,
        title: title ?? this.title,
        charStart: charStart ?? this.charStart,
        charEnd: charEnd ?? this.charEnd,
        byteStart: byteStart ?? this.byteStart,
        byteEnd: byteEnd ?? this.byteEnd,
      );
  Chapter copyWithCompanion(ChaptersCompanion data) {
    return Chapter(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      idx: data.idx.present ? data.idx.value : this.idx,
      title: data.title.present ? data.title.value : this.title,
      charStart: data.charStart.present ? data.charStart.value : this.charStart,
      charEnd: data.charEnd.present ? data.charEnd.value : this.charEnd,
      byteStart: data.byteStart.present ? data.byteStart.value : this.byteStart,
      byteEnd: data.byteEnd.present ? data.byteEnd.value : this.byteEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Chapter(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('idx: $idx, ')
          ..write('title: $title, ')
          ..write('charStart: $charStart, ')
          ..write('charEnd: $charEnd, ')
          ..write('byteStart: $byteStart, ')
          ..write('byteEnd: $byteEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, bookId, idx, title, charStart, charEnd, byteStart, byteEnd);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Chapter &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.idx == this.idx &&
          other.title == this.title &&
          other.charStart == this.charStart &&
          other.charEnd == this.charEnd &&
          other.byteStart == this.byteStart &&
          other.byteEnd == this.byteEnd);
}

class ChaptersCompanion extends UpdateCompanion<Chapter> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<int> idx;
  final Value<String> title;
  final Value<int> charStart;
  final Value<int> charEnd;
  final Value<int> byteStart;
  final Value<int> byteEnd;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.idx = const Value.absent(),
    this.title = const Value.absent(),
    this.charStart = const Value.absent(),
    this.charEnd = const Value.absent(),
    this.byteStart = const Value.absent(),
    this.byteEnd = const Value.absent(),
  });
  ChaptersCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required int idx,
    required String title,
    this.charStart = const Value.absent(),
    this.charEnd = const Value.absent(),
    required int byteStart,
    required int byteEnd,
  })  : bookId = Value(bookId),
        idx = Value(idx),
        title = Value(title),
        byteStart = Value(byteStart),
        byteEnd = Value(byteEnd);
  static Insertable<Chapter> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<int>? idx,
    Expression<String>? title,
    Expression<int>? charStart,
    Expression<int>? charEnd,
    Expression<int>? byteStart,
    Expression<int>? byteEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (idx != null) 'idx': idx,
      if (title != null) 'title': title,
      if (charStart != null) 'char_start': charStart,
      if (charEnd != null) 'char_end': charEnd,
      if (byteStart != null) 'byte_start': byteStart,
      if (byteEnd != null) 'byte_end': byteEnd,
    });
  }

  ChaptersCompanion copyWith(
      {Value<int>? id,
      Value<int>? bookId,
      Value<int>? idx,
      Value<String>? title,
      Value<int>? charStart,
      Value<int>? charEnd,
      Value<int>? byteStart,
      Value<int>? byteEnd}) {
    return ChaptersCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      idx: idx ?? this.idx,
      title: title ?? this.title,
      charStart: charStart ?? this.charStart,
      charEnd: charEnd ?? this.charEnd,
      byteStart: byteStart ?? this.byteStart,
      byteEnd: byteEnd ?? this.byteEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (idx.present) {
      map['idx'] = Variable<int>(idx.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (charStart.present) {
      map['char_start'] = Variable<int>(charStart.value);
    }
    if (charEnd.present) {
      map['char_end'] = Variable<int>(charEnd.value);
    }
    if (byteStart.present) {
      map['byte_start'] = Variable<int>(byteStart.value);
    }
    if (byteEnd.present) {
      map['byte_end'] = Variable<int>(byteEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('idx: $idx, ')
          ..write('title: $title, ')
          ..write('charStart: $charStart, ')
          ..write('charEnd: $charEnd, ')
          ..write('byteStart: $byteStart, ')
          ..write('byteEnd: $byteEnd')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _layerMeta = const VerificationMeta('layer');
  @override
  late final GeneratedColumn<String> layer = GeneratedColumn<String>(
      'layer', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _deprecatedMeta =
      const VerificationMeta('deprecated');
  @override
  late final GeneratedColumn<bool> deprecated = GeneratedColumn<bool>(
      'deprecated', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("deprecated" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _vocabVersionMeta =
      const VerificationMeta('vocabVersion');
  @override
  late final GeneratedColumn<String> vocabVersion = GeneratedColumn<String>(
      'vocab_version', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, layer, deprecated, vocabVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(Insertable<Tag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('layer')) {
      context.handle(
          _layerMeta, layer.isAcceptableOrUnknown(data['layer']!, _layerMeta));
    } else if (isInserting) {
      context.missing(_layerMeta);
    }
    if (data.containsKey('deprecated')) {
      context.handle(
          _deprecatedMeta,
          deprecated.isAcceptableOrUnknown(
              data['deprecated']!, _deprecatedMeta));
    }
    if (data.containsKey('vocab_version')) {
      context.handle(
          _vocabVersionMeta,
          vocabVersion.isAcceptableOrUnknown(
              data['vocab_version']!, _vocabVersionMeta));
    } else if (isInserting) {
      context.missing(_vocabVersionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {name, layer},
      ];
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      layer: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}layer'])!,
      deprecated: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}deprecated'])!,
      vocabVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vocab_version'])!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final int id;
  final String name;

  /// 英文层级：`l1` | `genre` | `structure` | `romance`
  final String layer;
  final bool deprecated;
  final String vocabVersion;
  const Tag(
      {required this.id,
      required this.name,
      required this.layer,
      required this.deprecated,
      required this.vocabVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['layer'] = Variable<String>(layer);
    map['deprecated'] = Variable<bool>(deprecated);
    map['vocab_version'] = Variable<String>(vocabVersion);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: Value(id),
      name: Value(name),
      layer: Value(layer),
      deprecated: Value(deprecated),
      vocabVersion: Value(vocabVersion),
    );
  }

  factory Tag.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      layer: serializer.fromJson<String>(json['layer']),
      deprecated: serializer.fromJson<bool>(json['deprecated']),
      vocabVersion: serializer.fromJson<String>(json['vocabVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'layer': serializer.toJson<String>(layer),
      'deprecated': serializer.toJson<bool>(deprecated),
      'vocabVersion': serializer.toJson<String>(vocabVersion),
    };
  }

  Tag copyWith(
          {int? id,
          String? name,
          String? layer,
          bool? deprecated,
          String? vocabVersion}) =>
      Tag(
        id: id ?? this.id,
        name: name ?? this.name,
        layer: layer ?? this.layer,
        deprecated: deprecated ?? this.deprecated,
        vocabVersion: vocabVersion ?? this.vocabVersion,
      );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      layer: data.layer.present ? data.layer.value : this.layer,
      deprecated:
          data.deprecated.present ? data.deprecated.value : this.deprecated,
      vocabVersion: data.vocabVersion.present
          ? data.vocabVersion.value
          : this.vocabVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('layer: $layer, ')
          ..write('deprecated: $deprecated, ')
          ..write('vocabVersion: $vocabVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, layer, deprecated, vocabVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.name == this.name &&
          other.layer == this.layer &&
          other.deprecated == this.deprecated &&
          other.vocabVersion == this.vocabVersion);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> layer;
  final Value<bool> deprecated;
  final Value<String> vocabVersion;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.layer = const Value.absent(),
    this.deprecated = const Value.absent(),
    this.vocabVersion = const Value.absent(),
  });
  TagsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String layer,
    this.deprecated = const Value.absent(),
    required String vocabVersion,
  })  : name = Value(name),
        layer = Value(layer),
        vocabVersion = Value(vocabVersion);
  static Insertable<Tag> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? layer,
    Expression<bool>? deprecated,
    Expression<String>? vocabVersion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (layer != null) 'layer': layer,
      if (deprecated != null) 'deprecated': deprecated,
      if (vocabVersion != null) 'vocab_version': vocabVersion,
    });
  }

  TagsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? layer,
      Value<bool>? deprecated,
      Value<String>? vocabVersion}) {
    return TagsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      layer: layer ?? this.layer,
      deprecated: deprecated ?? this.deprecated,
      vocabVersion: vocabVersion ?? this.vocabVersion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (layer.present) {
      map['layer'] = Variable<String>(layer.value);
    }
    if (deprecated.present) {
      map['deprecated'] = Variable<bool>(deprecated.value);
    }
    if (vocabVersion.present) {
      map['vocab_version'] = Variable<String>(vocabVersion.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('layer: $layer, ')
          ..write('deprecated: $deprecated, ')
          ..write('vocabVersion: $vocabVersion')
          ..write(')'))
        .toString();
  }
}

class $BookTagsTable extends BookTags with TableInfo<$BookTagsTable, BookTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
      'tag_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES tags (id) ON DELETE CASCADE'));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _confidenceMeta =
      const VerificationMeta('confidence');
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
      'confidence', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [bookId, tagId, source, confidence, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_tags';
  @override
  VerificationContext validateIntegrity(Insertable<BookTag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
          _tagIdMeta, tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta));
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
          _confidenceMeta,
          confidence.isAcceptableOrUnknown(
              data['confidence']!, _confidenceMeta));
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, tagId};
  @override
  BookTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookTag(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      tagId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tag_id'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      confidence: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}confidence'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BookTagsTable createAlias(String alias) {
    return $BookTagsTable(attachedDatabase, alias);
  }
}

class BookTag extends DataClass implements Insertable<BookTag> {
  final int bookId;
  final int tagId;
  final String source;
  final double confidence;
  final DateTime createdAt;
  const BookTag(
      {required this.bookId,
      required this.tagId,
      required this.source,
      required this.confidence,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['tag_id'] = Variable<int>(tagId);
    map['source'] = Variable<String>(source);
    map['confidence'] = Variable<double>(confidence);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookTagsCompanion toCompanion(bool nullToAbsent) {
    return BookTagsCompanion(
      bookId: Value(bookId),
      tagId: Value(tagId),
      source: Value(source),
      confidence: Value(confidence),
      createdAt: Value(createdAt),
    );
  }

  factory BookTag.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookTag(
      bookId: serializer.fromJson<int>(json['bookId']),
      tagId: serializer.fromJson<int>(json['tagId']),
      source: serializer.fromJson<String>(json['source']),
      confidence: serializer.fromJson<double>(json['confidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'tagId': serializer.toJson<int>(tagId),
      'source': serializer.toJson<String>(source),
      'confidence': serializer.toJson<double>(confidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BookTag copyWith(
          {int? bookId,
          int? tagId,
          String? source,
          double? confidence,
          DateTime? createdAt}) =>
      BookTag(
        bookId: bookId ?? this.bookId,
        tagId: tagId ?? this.tagId,
        source: source ?? this.source,
        confidence: confidence ?? this.confidence,
        createdAt: createdAt ?? this.createdAt,
      );
  BookTag copyWithCompanion(BookTagsCompanion data) {
    return BookTag(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      source: data.source.present ? data.source.value : this.source,
      confidence:
          data.confidence.present ? data.confidence.value : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookTag(')
          ..write('bookId: $bookId, ')
          ..write('tagId: $tagId, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, tagId, source, confidence, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookTag &&
          other.bookId == this.bookId &&
          other.tagId == this.tagId &&
          other.source == this.source &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt);
}

class BookTagsCompanion extends UpdateCompanion<BookTag> {
  final Value<int> bookId;
  final Value<int> tagId;
  final Value<String> source;
  final Value<double> confidence;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const BookTagsCompanion({
    this.bookId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.source = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookTagsCompanion.insert({
    required int bookId,
    required int tagId,
    required String source,
    required double confidence,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : bookId = Value(bookId),
        tagId = Value(tagId),
        source = Value(source),
        confidence = Value(confidence),
        createdAt = Value(createdAt);
  static Insertable<BookTag> custom({
    Expression<int>? bookId,
    Expression<int>? tagId,
    Expression<String>? source,
    Expression<double>? confidence,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (tagId != null) 'tag_id': tagId,
      if (source != null) 'source': source,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookTagsCompanion copyWith(
      {Value<int>? bookId,
      Value<int>? tagId,
      Value<String>? source,
      Value<double>? confidence,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return BookTagsCompanion(
      bookId: bookId ?? this.bookId,
      tagId: tagId ?? this.tagId,
      source: source ?? this.source,
      confidence: confidence ?? this.confidence,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookTagsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('tagId: $tagId, ')
          ..write('source: $source, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FreeTagsTable extends FreeTags with TableInfo<$FreeTagsTable, FreeTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FreeTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [bookId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'free_tags';
  @override
  VerificationContext validateIntegrity(Insertable<FreeTag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, name};
  @override
  FreeTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FreeTag(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
    );
  }

  @override
  $FreeTagsTable createAlias(String alias) {
    return $FreeTagsTable(attachedDatabase, alias);
  }
}

class FreeTag extends DataClass implements Insertable<FreeTag> {
  final int bookId;
  final String name;
  const FreeTag({required this.bookId, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['name'] = Variable<String>(name);
    return map;
  }

  FreeTagsCompanion toCompanion(bool nullToAbsent) {
    return FreeTagsCompanion(
      bookId: Value(bookId),
      name: Value(name),
    );
  }

  factory FreeTag.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FreeTag(
      bookId: serializer.fromJson<int>(json['bookId']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'name': serializer.toJson<String>(name),
    };
  }

  FreeTag copyWith({int? bookId, String? name}) => FreeTag(
        bookId: bookId ?? this.bookId,
        name: name ?? this.name,
      );
  FreeTag copyWithCompanion(FreeTagsCompanion data) {
    return FreeTag(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FreeTag(')
          ..write('bookId: $bookId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FreeTag &&
          other.bookId == this.bookId &&
          other.name == this.name);
}

class FreeTagsCompanion extends UpdateCompanion<FreeTag> {
  final Value<int> bookId;
  final Value<String> name;
  final Value<int> rowid;
  const FreeTagsCompanion({
    this.bookId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FreeTagsCompanion.insert({
    required int bookId,
    required String name,
    this.rowid = const Value.absent(),
  })  : bookId = Value(bookId),
        name = Value(name);
  static Insertable<FreeTag> custom({
    Expression<int>? bookId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FreeTagsCompanion copyWith(
      {Value<int>? bookId, Value<String>? name, Value<int>? rowid}) {
    return FreeTagsCompanion(
      bookId: bookId ?? this.bookId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FreeTagsCompanion(')
          ..write('bookId: $bookId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingProgressEntriesTable extends ReadingProgressEntries
    with TableInfo<$ReadingProgressEntriesTable, ReadingProgressEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingProgressEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _chapterIdxMeta =
      const VerificationMeta('chapterIdx');
  @override
  late final GeneratedColumn<int> chapterIdx = GeneratedColumn<int>(
      'chapter_idx', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _charOffsetMeta =
      const VerificationMeta('charOffset');
  @override
  late final GeneratedColumn<int> charOffset = GeneratedColumn<int>(
      'char_offset', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _anchorChapterTitleMeta =
      const VerificationMeta('anchorChapterTitle');
  @override
  late final GeneratedColumn<String> anchorChapterTitle =
      GeneratedColumn<String>('anchor_chapter_title', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _anchorTextMeta =
      const VerificationMeta('anchorText');
  @override
  late final GeneratedColumn<String> anchorText = GeneratedColumn<String>(
      'anchor_text', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        bookId,
        chapterIdx,
        charOffset,
        anchorChapterTitle,
        anchorText,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_progress_entries';
  @override
  VerificationContext validateIntegrity(
      Insertable<ReadingProgressEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    }
    if (data.containsKey('chapter_idx')) {
      context.handle(
          _chapterIdxMeta,
          chapterIdx.isAcceptableOrUnknown(
              data['chapter_idx']!, _chapterIdxMeta));
    } else if (isInserting) {
      context.missing(_chapterIdxMeta);
    }
    if (data.containsKey('char_offset')) {
      context.handle(
          _charOffsetMeta,
          charOffset.isAcceptableOrUnknown(
              data['char_offset']!, _charOffsetMeta));
    } else if (isInserting) {
      context.missing(_charOffsetMeta);
    }
    if (data.containsKey('anchor_chapter_title')) {
      context.handle(
          _anchorChapterTitleMeta,
          anchorChapterTitle.isAcceptableOrUnknown(
              data['anchor_chapter_title']!, _anchorChapterTitleMeta));
    }
    if (data.containsKey('anchor_text')) {
      context.handle(
          _anchorTextMeta,
          anchorText.isAcceptableOrUnknown(
              data['anchor_text']!, _anchorTextMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  ReadingProgressEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingProgressEntry(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      chapterIdx: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}chapter_idx'])!,
      charOffset: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}char_offset'])!,
      anchorChapterTitle: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}anchor_chapter_title']),
      anchorText: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}anchor_text']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ReadingProgressEntriesTable createAlias(String alias) {
    return $ReadingProgressEntriesTable(attachedDatabase, alias);
  }
}

class ReadingProgressEntry extends DataClass
    implements Insertable<ReadingProgressEntry> {
  final int bookId;
  final int chapterIdx;
  final int charOffset;
  final String? anchorChapterTitle;
  final String? anchorText;
  final DateTime updatedAt;
  const ReadingProgressEntry(
      {required this.bookId,
      required this.chapterIdx,
      required this.charOffset,
      this.anchorChapterTitle,
      this.anchorText,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['chapter_idx'] = Variable<int>(chapterIdx);
    map['char_offset'] = Variable<int>(charOffset);
    if (!nullToAbsent || anchorChapterTitle != null) {
      map['anchor_chapter_title'] = Variable<String>(anchorChapterTitle);
    }
    if (!nullToAbsent || anchorText != null) {
      map['anchor_text'] = Variable<String>(anchorText);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingProgressEntriesCompanion toCompanion(bool nullToAbsent) {
    return ReadingProgressEntriesCompanion(
      bookId: Value(bookId),
      chapterIdx: Value(chapterIdx),
      charOffset: Value(charOffset),
      anchorChapterTitle: anchorChapterTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorChapterTitle),
      anchorText: anchorText == null && nullToAbsent
          ? const Value.absent()
          : Value(anchorText),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingProgressEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingProgressEntry(
      bookId: serializer.fromJson<int>(json['bookId']),
      chapterIdx: serializer.fromJson<int>(json['chapterIdx']),
      charOffset: serializer.fromJson<int>(json['charOffset']),
      anchorChapterTitle:
          serializer.fromJson<String?>(json['anchorChapterTitle']),
      anchorText: serializer.fromJson<String?>(json['anchorText']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'chapterIdx': serializer.toJson<int>(chapterIdx),
      'charOffset': serializer.toJson<int>(charOffset),
      'anchorChapterTitle': serializer.toJson<String?>(anchorChapterTitle),
      'anchorText': serializer.toJson<String?>(anchorText),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingProgressEntry copyWith(
          {int? bookId,
          int? chapterIdx,
          int? charOffset,
          Value<String?> anchorChapterTitle = const Value.absent(),
          Value<String?> anchorText = const Value.absent(),
          DateTime? updatedAt}) =>
      ReadingProgressEntry(
        bookId: bookId ?? this.bookId,
        chapterIdx: chapterIdx ?? this.chapterIdx,
        charOffset: charOffset ?? this.charOffset,
        anchorChapterTitle: anchorChapterTitle.present
            ? anchorChapterTitle.value
            : this.anchorChapterTitle,
        anchorText: anchorText.present ? anchorText.value : this.anchorText,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ReadingProgressEntry copyWithCompanion(ReadingProgressEntriesCompanion data) {
    return ReadingProgressEntry(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapterIdx:
          data.chapterIdx.present ? data.chapterIdx.value : this.chapterIdx,
      charOffset:
          data.charOffset.present ? data.charOffset.value : this.charOffset,
      anchorChapterTitle: data.anchorChapterTitle.present
          ? data.anchorChapterTitle.value
          : this.anchorChapterTitle,
      anchorText:
          data.anchorText.present ? data.anchorText.value : this.anchorText,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressEntry(')
          ..write('bookId: $bookId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('charOffset: $charOffset, ')
          ..write('anchorChapterTitle: $anchorChapterTitle, ')
          ..write('anchorText: $anchorText, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, chapterIdx, charOffset,
      anchorChapterTitle, anchorText, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingProgressEntry &&
          other.bookId == this.bookId &&
          other.chapterIdx == this.chapterIdx &&
          other.charOffset == this.charOffset &&
          other.anchorChapterTitle == this.anchorChapterTitle &&
          other.anchorText == this.anchorText &&
          other.updatedAt == this.updatedAt);
}

class ReadingProgressEntriesCompanion
    extends UpdateCompanion<ReadingProgressEntry> {
  final Value<int> bookId;
  final Value<int> chapterIdx;
  final Value<int> charOffset;
  final Value<String?> anchorChapterTitle;
  final Value<String?> anchorText;
  final Value<DateTime> updatedAt;
  const ReadingProgressEntriesCompanion({
    this.bookId = const Value.absent(),
    this.chapterIdx = const Value.absent(),
    this.charOffset = const Value.absent(),
    this.anchorChapterTitle = const Value.absent(),
    this.anchorText = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReadingProgressEntriesCompanion.insert({
    this.bookId = const Value.absent(),
    required int chapterIdx,
    required int charOffset,
    this.anchorChapterTitle = const Value.absent(),
    this.anchorText = const Value.absent(),
    required DateTime updatedAt,
  })  : chapterIdx = Value(chapterIdx),
        charOffset = Value(charOffset),
        updatedAt = Value(updatedAt);
  static Insertable<ReadingProgressEntry> custom({
    Expression<int>? bookId,
    Expression<int>? chapterIdx,
    Expression<int>? charOffset,
    Expression<String>? anchorChapterTitle,
    Expression<String>? anchorText,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (chapterIdx != null) 'chapter_idx': chapterIdx,
      if (charOffset != null) 'char_offset': charOffset,
      if (anchorChapterTitle != null)
        'anchor_chapter_title': anchorChapterTitle,
      if (anchorText != null) 'anchor_text': anchorText,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReadingProgressEntriesCompanion copyWith(
      {Value<int>? bookId,
      Value<int>? chapterIdx,
      Value<int>? charOffset,
      Value<String?>? anchorChapterTitle,
      Value<String?>? anchorText,
      Value<DateTime>? updatedAt}) {
    return ReadingProgressEntriesCompanion(
      bookId: bookId ?? this.bookId,
      chapterIdx: chapterIdx ?? this.chapterIdx,
      charOffset: charOffset ?? this.charOffset,
      anchorChapterTitle: anchorChapterTitle ?? this.anchorChapterTitle,
      anchorText: anchorText ?? this.anchorText,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (chapterIdx.present) {
      map['chapter_idx'] = Variable<int>(chapterIdx.value);
    }
    if (charOffset.present) {
      map['char_offset'] = Variable<int>(charOffset.value);
    }
    if (anchorChapterTitle.present) {
      map['anchor_chapter_title'] = Variable<String>(anchorChapterTitle.value);
    }
    if (anchorText.present) {
      map['anchor_text'] = Variable<String>(anchorText.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingProgressEntriesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('chapterIdx: $chapterIdx, ')
          ..write('charOffset: $charOffset, ')
          ..write('anchorChapterTitle: $anchorChapterTitle, ')
          ..write('anchorText: $anchorText, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $DuplicateLinksTable extends DuplicateLinks
    with TableInfo<$DuplicateLinksTable, DuplicateLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuplicateLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _canonicalIdMeta =
      const VerificationMeta('canonicalId');
  @override
  late final GeneratedColumn<int> canonicalId = GeneratedColumn<int>(
      'canonical_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _matchTypeMeta =
      const VerificationMeta('matchType');
  @override
  late final GeneratedColumn<String> matchType = GeneratedColumn<String>(
      'match_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _similarityMeta =
      const VerificationMeta('similarity');
  @override
  late final GeneratedColumn<double> similarity = GeneratedColumn<double>(
      'similarity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _confirmedMeta =
      const VerificationMeta('confirmed');
  @override
  late final GeneratedColumn<int> confirmed = GeneratedColumn<int>(
      'confirmed', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [bookId, canonicalId, matchType, similarity, confirmed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'duplicate_links';
  @override
  VerificationContext validateIntegrity(Insertable<DuplicateLink> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('canonical_id')) {
      context.handle(
          _canonicalIdMeta,
          canonicalId.isAcceptableOrUnknown(
              data['canonical_id']!, _canonicalIdMeta));
    } else if (isInserting) {
      context.missing(_canonicalIdMeta);
    }
    if (data.containsKey('match_type')) {
      context.handle(_matchTypeMeta,
          matchType.isAcceptableOrUnknown(data['match_type']!, _matchTypeMeta));
    } else if (isInserting) {
      context.missing(_matchTypeMeta);
    }
    if (data.containsKey('similarity')) {
      context.handle(
          _similarityMeta,
          similarity.isAcceptableOrUnknown(
              data['similarity']!, _similarityMeta));
    } else if (isInserting) {
      context.missing(_similarityMeta);
    }
    if (data.containsKey('confirmed')) {
      context.handle(_confirmedMeta,
          confirmed.isAcceptableOrUnknown(data['confirmed']!, _confirmedMeta));
    } else if (isInserting) {
      context.missing(_confirmedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, canonicalId};
  @override
  DuplicateLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuplicateLink(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      canonicalId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}canonical_id'])!,
      matchType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}match_type'])!,
      similarity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}similarity'])!,
      confirmed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}confirmed'])!,
    );
  }

  @override
  $DuplicateLinksTable createAlias(String alias) {
    return $DuplicateLinksTable(attachedDatabase, alias);
  }
}

class DuplicateLink extends DataClass implements Insertable<DuplicateLink> {
  final int bookId;
  final int canonicalId;
  final String matchType;
  final double similarity;

  /// 1 = 自动合并（强证据） | 0 = 疑似待确认 | -1 = 用户否决
  final int confirmed;
  const DuplicateLink(
      {required this.bookId,
      required this.canonicalId,
      required this.matchType,
      required this.similarity,
      required this.confirmed});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['canonical_id'] = Variable<int>(canonicalId);
    map['match_type'] = Variable<String>(matchType);
    map['similarity'] = Variable<double>(similarity);
    map['confirmed'] = Variable<int>(confirmed);
    return map;
  }

  DuplicateLinksCompanion toCompanion(bool nullToAbsent) {
    return DuplicateLinksCompanion(
      bookId: Value(bookId),
      canonicalId: Value(canonicalId),
      matchType: Value(matchType),
      similarity: Value(similarity),
      confirmed: Value(confirmed),
    );
  }

  factory DuplicateLink.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuplicateLink(
      bookId: serializer.fromJson<int>(json['bookId']),
      canonicalId: serializer.fromJson<int>(json['canonicalId']),
      matchType: serializer.fromJson<String>(json['matchType']),
      similarity: serializer.fromJson<double>(json['similarity']),
      confirmed: serializer.fromJson<int>(json['confirmed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'canonicalId': serializer.toJson<int>(canonicalId),
      'matchType': serializer.toJson<String>(matchType),
      'similarity': serializer.toJson<double>(similarity),
      'confirmed': serializer.toJson<int>(confirmed),
    };
  }

  DuplicateLink copyWith(
          {int? bookId,
          int? canonicalId,
          String? matchType,
          double? similarity,
          int? confirmed}) =>
      DuplicateLink(
        bookId: bookId ?? this.bookId,
        canonicalId: canonicalId ?? this.canonicalId,
        matchType: matchType ?? this.matchType,
        similarity: similarity ?? this.similarity,
        confirmed: confirmed ?? this.confirmed,
      );
  DuplicateLink copyWithCompanion(DuplicateLinksCompanion data) {
    return DuplicateLink(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      canonicalId:
          data.canonicalId.present ? data.canonicalId.value : this.canonicalId,
      matchType: data.matchType.present ? data.matchType.value : this.matchType,
      similarity:
          data.similarity.present ? data.similarity.value : this.similarity,
      confirmed: data.confirmed.present ? data.confirmed.value : this.confirmed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuplicateLink(')
          ..write('bookId: $bookId, ')
          ..write('canonicalId: $canonicalId, ')
          ..write('matchType: $matchType, ')
          ..write('similarity: $similarity, ')
          ..write('confirmed: $confirmed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(bookId, canonicalId, matchType, similarity, confirmed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuplicateLink &&
          other.bookId == this.bookId &&
          other.canonicalId == this.canonicalId &&
          other.matchType == this.matchType &&
          other.similarity == this.similarity &&
          other.confirmed == this.confirmed);
}

class DuplicateLinksCompanion extends UpdateCompanion<DuplicateLink> {
  final Value<int> bookId;
  final Value<int> canonicalId;
  final Value<String> matchType;
  final Value<double> similarity;
  final Value<int> confirmed;
  final Value<int> rowid;
  const DuplicateLinksCompanion({
    this.bookId = const Value.absent(),
    this.canonicalId = const Value.absent(),
    this.matchType = const Value.absent(),
    this.similarity = const Value.absent(),
    this.confirmed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DuplicateLinksCompanion.insert({
    required int bookId,
    required int canonicalId,
    required String matchType,
    required double similarity,
    required int confirmed,
    this.rowid = const Value.absent(),
  })  : bookId = Value(bookId),
        canonicalId = Value(canonicalId),
        matchType = Value(matchType),
        similarity = Value(similarity),
        confirmed = Value(confirmed);
  static Insertable<DuplicateLink> custom({
    Expression<int>? bookId,
    Expression<int>? canonicalId,
    Expression<String>? matchType,
    Expression<double>? similarity,
    Expression<int>? confirmed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (canonicalId != null) 'canonical_id': canonicalId,
      if (matchType != null) 'match_type': matchType,
      if (similarity != null) 'similarity': similarity,
      if (confirmed != null) 'confirmed': confirmed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DuplicateLinksCompanion copyWith(
      {Value<int>? bookId,
      Value<int>? canonicalId,
      Value<String>? matchType,
      Value<double>? similarity,
      Value<int>? confirmed,
      Value<int>? rowid}) {
    return DuplicateLinksCompanion(
      bookId: bookId ?? this.bookId,
      canonicalId: canonicalId ?? this.canonicalId,
      matchType: matchType ?? this.matchType,
      similarity: similarity ?? this.similarity,
      confirmed: confirmed ?? this.confirmed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (canonicalId.present) {
      map['canonical_id'] = Variable<int>(canonicalId.value);
    }
    if (matchType.present) {
      map['match_type'] = Variable<String>(matchType.value);
    }
    if (similarity.present) {
      map['similarity'] = Variable<double>(similarity.value);
    }
    if (confirmed.present) {
      map['confirmed'] = Variable<int>(confirmed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuplicateLinksCompanion(')
          ..write('bookId: $bookId, ')
          ..write('canonicalId: $canonicalId, ')
          ..write('matchType: $matchType, ')
          ..write('similarity: $similarity, ')
          ..write('confirmed: $confirmed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagJobsTable extends TagJobs with TableInfo<$TagJobsTable, TagJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, bookId, status, attempts, lastError, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tag_jobs';
  @override
  VerificationContext validateIntegrity(Insertable<TagJob> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TagJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TagJob(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $TagJobsTable createAlias(String alias) {
    return $TagJobsTable(attachedDatabase, alias);
  }
}

class TagJob extends DataClass implements Insertable<TagJob> {
  final int id;
  final int bookId;
  final String status;
  final int attempts;
  final String? lastError;
  final DateTime createdAt;
  const TagJob(
      {required this.id,
      required this.bookId,
      required this.status,
      required this.attempts,
      this.lastError,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['book_id'] = Variable<int>(bookId);
    map['status'] = Variable<String>(status);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TagJobsCompanion toCompanion(bool nullToAbsent) {
    return TagJobsCompanion(
      id: Value(id),
      bookId: Value(bookId),
      status: Value(status),
      attempts: Value(attempts),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
    );
  }

  factory TagJob.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TagJob(
      id: serializer.fromJson<int>(json['id']),
      bookId: serializer.fromJson<int>(json['bookId']),
      status: serializer.fromJson<String>(json['status']),
      attempts: serializer.fromJson<int>(json['attempts']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'bookId': serializer.toJson<int>(bookId),
      'status': serializer.toJson<String>(status),
      'attempts': serializer.toJson<int>(attempts),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TagJob copyWith(
          {int? id,
          int? bookId,
          String? status,
          int? attempts,
          Value<String?> lastError = const Value.absent(),
          DateTime? createdAt}) =>
      TagJob(
        id: id ?? this.id,
        bookId: bookId ?? this.bookId,
        status: status ?? this.status,
        attempts: attempts ?? this.attempts,
        lastError: lastError.present ? lastError.value : this.lastError,
        createdAt: createdAt ?? this.createdAt,
      );
  TagJob copyWithCompanion(TagJobsCompanion data) {
    return TagJob(
      id: data.id.present ? data.id.value : this.id,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TagJob(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, bookId, status, attempts, lastError, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TagJob &&
          other.id == this.id &&
          other.bookId == this.bookId &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt);
}

class TagJobsCompanion extends UpdateCompanion<TagJob> {
  final Value<int> id;
  final Value<int> bookId;
  final Value<String> status;
  final Value<int> attempts;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  const TagJobsCompanion({
    this.id = const Value.absent(),
    this.bookId = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TagJobsCompanion.insert({
    this.id = const Value.absent(),
    required int bookId,
    required String status,
    this.attempts = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
  })  : bookId = Value(bookId),
        status = Value(status),
        createdAt = Value(createdAt);
  static Insertable<TagJob> custom({
    Expression<int>? id,
    Expression<int>? bookId,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bookId != null) 'book_id': bookId,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TagJobsCompanion copyWith(
      {Value<int>? id,
      Value<int>? bookId,
      Value<String>? status,
      Value<int>? attempts,
      Value<String?>? lastError,
      Value<DateTime>? createdAt}) {
    return TagJobsCompanion(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagJobsCompanion(')
          ..write('id: $id, ')
          ..write('bookId: $bookId, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BookImagesTable extends BookImages
    with TableInfo<$BookImagesTable, BookImage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  @override
  late final GeneratedColumn<int> bookId = GeneratedColumn<int>(
      'book_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES books (id) ON DELETE CASCADE'));
  static const VerificationMeta _srcMeta = const VerificationMeta('src');
  @override
  late final GeneratedColumn<String> src = GeneratedColumn<String>(
      'src', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _filePathMeta =
      const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
      'file_path', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
      'width', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
      'height', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [bookId, src, filePath, width, height];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book_images';
  @override
  VerificationContext validateIntegrity(Insertable<BookImage> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(_bookIdMeta,
          bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta));
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('src')) {
      context.handle(
          _srcMeta, src.isAcceptableOrUnknown(data['src']!, _srcMeta));
    } else if (isInserting) {
      context.missing(_srcMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta,
          filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
          _widthMeta, width.isAcceptableOrUnknown(data['width']!, _widthMeta));
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(_heightMeta,
          height.isAcceptableOrUnknown(data['height']!, _heightMeta));
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, src};
  @override
  BookImage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookImage(
      bookId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}book_id'])!,
      src: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}src'])!,
      filePath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      width: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}width'])!,
      height: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}height'])!,
    );
  }

  @override
  $BookImagesTable createAlias(String alias) {
    return $BookImagesTable(attachedDatabase, alias);
  }
}

class BookImage extends DataClass implements Insertable<BookImage> {
  final int bookId;
  final String src;
  final String filePath;
  final int width;
  final int height;
  const BookImage(
      {required this.bookId,
      required this.src,
      required this.filePath,
      required this.width,
      required this.height});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<int>(bookId);
    map['src'] = Variable<String>(src);
    map['file_path'] = Variable<String>(filePath);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    return map;
  }

  BookImagesCompanion toCompanion(bool nullToAbsent) {
    return BookImagesCompanion(
      bookId: Value(bookId),
      src: Value(src),
      filePath: Value(filePath),
      width: Value(width),
      height: Value(height),
    );
  }

  factory BookImage.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookImage(
      bookId: serializer.fromJson<int>(json['bookId']),
      src: serializer.fromJson<String>(json['src']),
      filePath: serializer.fromJson<String>(json['filePath']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'bookId': serializer.toJson<int>(bookId),
      'src': serializer.toJson<String>(src),
      'filePath': serializer.toJson<String>(filePath),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
    };
  }

  BookImage copyWith(
          {int? bookId,
          String? src,
          String? filePath,
          int? width,
          int? height}) =>
      BookImage(
        bookId: bookId ?? this.bookId,
        src: src ?? this.src,
        filePath: filePath ?? this.filePath,
        width: width ?? this.width,
        height: height ?? this.height,
      );
  BookImage copyWithCompanion(BookImagesCompanion data) {
    return BookImage(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      src: data.src.present ? data.src.value : this.src,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookImage(')
          ..write('bookId: $bookId, ')
          ..write('src: $src, ')
          ..write('filePath: $filePath, ')
          ..write('width: $width, ')
          ..write('height: $height')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(bookId, src, filePath, width, height);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookImage &&
          other.bookId == this.bookId &&
          other.src == this.src &&
          other.filePath == this.filePath &&
          other.width == this.width &&
          other.height == this.height);
}

class BookImagesCompanion extends UpdateCompanion<BookImage> {
  final Value<int> bookId;
  final Value<String> src;
  final Value<String> filePath;
  final Value<int> width;
  final Value<int> height;
  final Value<int> rowid;
  const BookImagesCompanion({
    this.bookId = const Value.absent(),
    this.src = const Value.absent(),
    this.filePath = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookImagesCompanion.insert({
    required int bookId,
    required String src,
    required String filePath,
    required int width,
    required int height,
    this.rowid = const Value.absent(),
  })  : bookId = Value(bookId),
        src = Value(src),
        filePath = Value(filePath),
        width = Value(width),
        height = Value(height);
  static Insertable<BookImage> custom({
    Expression<int>? bookId,
    Expression<String>? src,
    Expression<String>? filePath,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (src != null) 'src': src,
      if (filePath != null) 'file_path': filePath,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookImagesCompanion copyWith(
      {Value<int>? bookId,
      Value<String>? src,
      Value<String>? filePath,
      Value<int>? width,
      Value<int>? height,
      Value<int>? rowid}) {
    return BookImagesCompanion(
      bookId: bookId ?? this.bookId,
      src: src ?? this.src,
      filePath: filePath ?? this.filePath,
      width: width ?? this.width,
      height: height ?? this.height,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<int>(bookId.value);
    }
    if (src.present) {
      map['src'] = Variable<String>(src.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookImagesCompanion(')
          ..write('bookId: $bookId, ')
          ..write('src: $src, ')
          ..write('filePath: $filePath, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<Setting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory Setting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) => Setting(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BooksTable books = $BooksTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $BookTagsTable bookTags = $BookTagsTable(this);
  late final $FreeTagsTable freeTags = $FreeTagsTable(this);
  late final $ReadingProgressEntriesTable readingProgressEntries =
      $ReadingProgressEntriesTable(this);
  late final $DuplicateLinksTable duplicateLinks = $DuplicateLinksTable(this);
  late final $TagJobsTable tagJobs = $TagJobsTable(this);
  late final $BookImagesTable bookImages = $BookImagesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        books,
        chapters,
        tags,
        bookTags,
        freeTags,
        readingProgressEntries,
        duplicateLinks,
        tagJobs,
        bookImages,
        settings
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('chapters', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('book_tags', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('tags',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('book_tags', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('free_tags', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('reading_progress_entries', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('duplicate_links', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('duplicate_links', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('tag_jobs', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('books',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('book_images', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$BooksTableCreateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  required String title,
  Value<String?> author,
  required String filePath,
  Value<String?> fileUri,
  required String fileHash,
  Value<String?> contentHash,
  required int fileSize,
  required String format,
  required String encoding,
  Value<int> wordCount,
  Value<int> chapterCount,
  Value<int?> canonicalId,
  required DateTime addedAt,
  Value<DateTime?> lastReadAt,
  Value<DateTime?> sourceModified,
  Value<int> indexVersion,
  Value<double?> tagConfidence,
  Value<String?> tagReason,
  Value<String?> tagVocabVersion,
  Value<bool> tagReviewPending,
});
typedef $$BooksTableUpdateCompanionBuilder = BooksCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String?> author,
  Value<String> filePath,
  Value<String?> fileUri,
  Value<String> fileHash,
  Value<String?> contentHash,
  Value<int> fileSize,
  Value<String> format,
  Value<String> encoding,
  Value<int> wordCount,
  Value<int> chapterCount,
  Value<int?> canonicalId,
  Value<DateTime> addedAt,
  Value<DateTime?> lastReadAt,
  Value<DateTime?> sourceModified,
  Value<int> indexVersion,
  Value<double?> tagConfidence,
  Value<String?> tagReason,
  Value<String?> tagVocabVersion,
  Value<bool> tagReviewPending,
});

final class $$BooksTableReferences
    extends BaseReferences<_$AppDatabase, $BooksTable, Book> {
  $$BooksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChaptersTable, List<Chapter>> _chaptersRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.chapters,
          aliasName: 'books__id__chapters__book_id');

  $$ChaptersTableProcessedTableManager get chaptersRefs {
    final manager = $$ChaptersTableTableManager($_db, $_db.chapters)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chaptersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BookTagsTable, List<BookTag>> _bookTagsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.bookTags,
          aliasName: 'books__id__book_tags__book_id');

  $$BookTagsTableProcessedTableManager get bookTagsRefs {
    final manager = $$BookTagsTableTableManager($_db, $_db.bookTags)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookTagsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$FreeTagsTable, List<FreeTag>> _freeTagsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.freeTags,
          aliasName: 'books__id__free_tags__book_id');

  $$FreeTagsTableProcessedTableManager get freeTagsRefs {
    final manager = $$FreeTagsTableTableManager($_db, $_db.freeTags)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_freeTagsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$ReadingProgressEntriesTable,
      List<ReadingProgressEntry>> _readingProgressEntriesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.readingProgressEntries,
          aliasName: 'books__id__reading_progress_entries__book_id');

  $$ReadingProgressEntriesTableProcessedTableManager
      get readingProgressEntriesRefs {
    final manager = $$ReadingProgressEntriesTableTableManager(
            $_db, $_db.readingProgressEntries)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_readingProgressEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DuplicateLinksTable, List<DuplicateLink>>
      _duplicateLinksRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.duplicateLinks,
              aliasName: 'books__id__duplicate_links__book_id');

  $$DuplicateLinksTableProcessedTableManager get duplicateLinksRefs {
    final manager = $$DuplicateLinksTableTableManager($_db, $_db.duplicateLinks)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_duplicateLinksRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DuplicateLinksTable, List<DuplicateLink>>
      _canonicalDuplicateLinksTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.duplicateLinks,
              aliasName: 'books__id__duplicate_links__canonical_id');

  $$DuplicateLinksTableProcessedTableManager get canonicalDuplicateLinks {
    final manager = $$DuplicateLinksTableTableManager($_db, $_db.duplicateLinks)
        .filter((f) => f.canonicalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache =
        $_typedResult.readTableOrNull(_canonicalDuplicateLinksTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$TagJobsTable, List<TagJob>> _tagJobsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.tagJobs,
          aliasName: 'books__id__tag_jobs__book_id');

  $$TagJobsTableProcessedTableManager get tagJobsRefs {
    final manager = $$TagJobsTableTableManager($_db, $_db.tagJobs)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tagJobsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$BookImagesTable, List<BookImage>>
      _bookImagesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.bookImages,
              aliasName: 'books__id__book_images__book_id');

  $$BookImagesTableProcessedTableManager get bookImagesRefs {
    final manager = $$BookImagesTableTableManager($_db, $_db.bookImages)
        .filter((f) => f.bookId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookImagesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$BooksTableFilterComposer extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileUri => $composableBuilder(
      column: $table.fileUri, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fileHash => $composableBuilder(
      column: $table.fileHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get format => $composableBuilder(
      column: $table.format, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get encoding => $composableBuilder(
      column: $table.encoding, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wordCount => $composableBuilder(
      column: $table.wordCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get canonicalId => $composableBuilder(
      column: $table.canonicalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get sourceModified => $composableBuilder(
      column: $table.sourceModified,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get indexVersion => $composableBuilder(
      column: $table.indexVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get tagConfidence => $composableBuilder(
      column: $table.tagConfidence, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagReason => $composableBuilder(
      column: $table.tagReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tagVocabVersion => $composableBuilder(
      column: $table.tagVocabVersion,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get tagReviewPending => $composableBuilder(
      column: $table.tagReviewPending,
      builder: (column) => ColumnFilters(column));

  Expression<bool> chaptersRefs(
      Expression<bool> Function($$ChaptersTableFilterComposer f) f) {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.chapters,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ChaptersTableFilterComposer(
              $db: $db,
              $table: $db.chapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> bookTagsRefs(
      Expression<bool> Function($$BookTagsTableFilterComposer f) f) {
    final $$BookTagsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookTags,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookTagsTableFilterComposer(
              $db: $db,
              $table: $db.bookTags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> freeTagsRefs(
      Expression<bool> Function($$FreeTagsTableFilterComposer f) f) {
    final $$FreeTagsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.freeTags,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FreeTagsTableFilterComposer(
              $db: $db,
              $table: $db.freeTags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> readingProgressEntriesRefs(
      Expression<bool> Function($$ReadingProgressEntriesTableFilterComposer f)
          f) {
    final $$ReadingProgressEntriesTableFilterComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.readingProgressEntries,
            getReferencedColumn: (t) => t.bookId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ReadingProgressEntriesTableFilterComposer(
                  $db: $db,
                  $table: $db.readingProgressEntries,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<bool> duplicateLinksRefs(
      Expression<bool> Function($$DuplicateLinksTableFilterComposer f) f) {
    final $$DuplicateLinksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.duplicateLinks,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DuplicateLinksTableFilterComposer(
              $db: $db,
              $table: $db.duplicateLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> canonicalDuplicateLinks(
      Expression<bool> Function($$DuplicateLinksTableFilterComposer f) f) {
    final $$DuplicateLinksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.duplicateLinks,
        getReferencedColumn: (t) => t.canonicalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DuplicateLinksTableFilterComposer(
              $db: $db,
              $table: $db.duplicateLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> tagJobsRefs(
      Expression<bool> Function($$TagJobsTableFilterComposer f) f) {
    final $$TagJobsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.tagJobs,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TagJobsTableFilterComposer(
              $db: $db,
              $table: $db.tagJobs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> bookImagesRefs(
      Expression<bool> Function($$BookImagesTableFilterComposer f) f) {
    final $$BookImagesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookImages,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookImagesTableFilterComposer(
              $db: $db,
              $table: $db.bookImages,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BooksTableOrderingComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get author => $composableBuilder(
      column: $table.author, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileUri => $composableBuilder(
      column: $table.fileUri, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fileHash => $composableBuilder(
      column: $table.fileHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fileSize => $composableBuilder(
      column: $table.fileSize, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get format => $composableBuilder(
      column: $table.format, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get encoding => $composableBuilder(
      column: $table.encoding, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wordCount => $composableBuilder(
      column: $table.wordCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get canonicalId => $composableBuilder(
      column: $table.canonicalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
      column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get sourceModified => $composableBuilder(
      column: $table.sourceModified,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get indexVersion => $composableBuilder(
      column: $table.indexVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get tagConfidence => $composableBuilder(
      column: $table.tagConfidence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagReason => $composableBuilder(
      column: $table.tagReason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tagVocabVersion => $composableBuilder(
      column: $table.tagVocabVersion,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get tagReviewPending => $composableBuilder(
      column: $table.tagReviewPending,
      builder: (column) => ColumnOrderings(column));
}

class $$BooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BooksTable> {
  $$BooksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get fileUri =>
      $composableBuilder(column: $table.fileUri, builder: (column) => column);

  GeneratedColumn<String> get fileHash =>
      $composableBuilder(column: $table.fileHash, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get encoding =>
      $composableBuilder(column: $table.encoding, builder: (column) => column);

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  GeneratedColumn<int> get chapterCount => $composableBuilder(
      column: $table.chapterCount, builder: (column) => column);

  GeneratedColumn<int> get canonicalId => $composableBuilder(
      column: $table.canonicalId, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
      column: $table.lastReadAt, builder: (column) => column);

  GeneratedColumn<DateTime> get sourceModified => $composableBuilder(
      column: $table.sourceModified, builder: (column) => column);

  GeneratedColumn<int> get indexVersion => $composableBuilder(
      column: $table.indexVersion, builder: (column) => column);

  GeneratedColumn<double> get tagConfidence => $composableBuilder(
      column: $table.tagConfidence, builder: (column) => column);

  GeneratedColumn<String> get tagReason =>
      $composableBuilder(column: $table.tagReason, builder: (column) => column);

  GeneratedColumn<String> get tagVocabVersion => $composableBuilder(
      column: $table.tagVocabVersion, builder: (column) => column);

  GeneratedColumn<bool> get tagReviewPending => $composableBuilder(
      column: $table.tagReviewPending, builder: (column) => column);

  Expression<T> chaptersRefs<T extends Object>(
      Expression<T> Function($$ChaptersTableAnnotationComposer a) f) {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.chapters,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ChaptersTableAnnotationComposer(
              $db: $db,
              $table: $db.chapters,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> bookTagsRefs<T extends Object>(
      Expression<T> Function($$BookTagsTableAnnotationComposer a) f) {
    final $$BookTagsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookTags,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookTagsTableAnnotationComposer(
              $db: $db,
              $table: $db.bookTags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> freeTagsRefs<T extends Object>(
      Expression<T> Function($$FreeTagsTableAnnotationComposer a) f) {
    final $$FreeTagsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.freeTags,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FreeTagsTableAnnotationComposer(
              $db: $db,
              $table: $db.freeTags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> readingProgressEntriesRefs<T extends Object>(
      Expression<T> Function($$ReadingProgressEntriesTableAnnotationComposer a)
          f) {
    final $$ReadingProgressEntriesTableAnnotationComposer composer =
        $composerBuilder(
            composer: this,
            getCurrentColumn: (t) => t.id,
            referencedTable: $db.readingProgressEntries,
            getReferencedColumn: (t) => t.bookId,
            builder: (joinBuilder,
                    {$addJoinBuilderToRootComposer,
                    $removeJoinBuilderFromRootComposer}) =>
                $$ReadingProgressEntriesTableAnnotationComposer(
                  $db: $db,
                  $table: $db.readingProgressEntries,
                  $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                  joinBuilder: joinBuilder,
                  $removeJoinBuilderFromRootComposer:
                      $removeJoinBuilderFromRootComposer,
                ));
    return f(composer);
  }

  Expression<T> duplicateLinksRefs<T extends Object>(
      Expression<T> Function($$DuplicateLinksTableAnnotationComposer a) f) {
    final $$DuplicateLinksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.duplicateLinks,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DuplicateLinksTableAnnotationComposer(
              $db: $db,
              $table: $db.duplicateLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> canonicalDuplicateLinks<T extends Object>(
      Expression<T> Function($$DuplicateLinksTableAnnotationComposer a) f) {
    final $$DuplicateLinksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.duplicateLinks,
        getReferencedColumn: (t) => t.canonicalId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DuplicateLinksTableAnnotationComposer(
              $db: $db,
              $table: $db.duplicateLinks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> tagJobsRefs<T extends Object>(
      Expression<T> Function($$TagJobsTableAnnotationComposer a) f) {
    final $$TagJobsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.tagJobs,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TagJobsTableAnnotationComposer(
              $db: $db,
              $table: $db.tagJobs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> bookImagesRefs<T extends Object>(
      Expression<T> Function($$BookImagesTableAnnotationComposer a) f) {
    final $$BookImagesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookImages,
        getReferencedColumn: (t) => t.bookId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookImagesTableAnnotationComposer(
              $db: $db,
              $table: $db.bookImages,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$BooksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BooksTable,
    Book,
    $$BooksTableFilterComposer,
    $$BooksTableOrderingComposer,
    $$BooksTableAnnotationComposer,
    $$BooksTableCreateCompanionBuilder,
    $$BooksTableUpdateCompanionBuilder,
    (Book, $$BooksTableReferences),
    Book,
    PrefetchHooks Function(
        {bool chaptersRefs,
        bool bookTagsRefs,
        bool freeTagsRefs,
        bool readingProgressEntriesRefs,
        bool duplicateLinksRefs,
        bool canonicalDuplicateLinks,
        bool tagJobsRefs,
        bool bookImagesRefs})> {
  $$BooksTableTableManager(_$AppDatabase db, $BooksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String?> author = const Value.absent(),
            Value<String> filePath = const Value.absent(),
            Value<String?> fileUri = const Value.absent(),
            Value<String> fileHash = const Value.absent(),
            Value<String?> contentHash = const Value.absent(),
            Value<int> fileSize = const Value.absent(),
            Value<String> format = const Value.absent(),
            Value<String> encoding = const Value.absent(),
            Value<int> wordCount = const Value.absent(),
            Value<int> chapterCount = const Value.absent(),
            Value<int?> canonicalId = const Value.absent(),
            Value<DateTime> addedAt = const Value.absent(),
            Value<DateTime?> lastReadAt = const Value.absent(),
            Value<DateTime?> sourceModified = const Value.absent(),
            Value<int> indexVersion = const Value.absent(),
            Value<double?> tagConfidence = const Value.absent(),
            Value<String?> tagReason = const Value.absent(),
            Value<String?> tagVocabVersion = const Value.absent(),
            Value<bool> tagReviewPending = const Value.absent(),
          }) =>
              BooksCompanion(
            id: id,
            title: title,
            author: author,
            filePath: filePath,
            fileUri: fileUri,
            fileHash: fileHash,
            contentHash: contentHash,
            fileSize: fileSize,
            format: format,
            encoding: encoding,
            wordCount: wordCount,
            chapterCount: chapterCount,
            canonicalId: canonicalId,
            addedAt: addedAt,
            lastReadAt: lastReadAt,
            sourceModified: sourceModified,
            indexVersion: indexVersion,
            tagConfidence: tagConfidence,
            tagReason: tagReason,
            tagVocabVersion: tagVocabVersion,
            tagReviewPending: tagReviewPending,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            Value<String?> author = const Value.absent(),
            required String filePath,
            Value<String?> fileUri = const Value.absent(),
            required String fileHash,
            Value<String?> contentHash = const Value.absent(),
            required int fileSize,
            required String format,
            required String encoding,
            Value<int> wordCount = const Value.absent(),
            Value<int> chapterCount = const Value.absent(),
            Value<int?> canonicalId = const Value.absent(),
            required DateTime addedAt,
            Value<DateTime?> lastReadAt = const Value.absent(),
            Value<DateTime?> sourceModified = const Value.absent(),
            Value<int> indexVersion = const Value.absent(),
            Value<double?> tagConfidence = const Value.absent(),
            Value<String?> tagReason = const Value.absent(),
            Value<String?> tagVocabVersion = const Value.absent(),
            Value<bool> tagReviewPending = const Value.absent(),
          }) =>
              BooksCompanion.insert(
            id: id,
            title: title,
            author: author,
            filePath: filePath,
            fileUri: fileUri,
            fileHash: fileHash,
            contentHash: contentHash,
            fileSize: fileSize,
            format: format,
            encoding: encoding,
            wordCount: wordCount,
            chapterCount: chapterCount,
            canonicalId: canonicalId,
            addedAt: addedAt,
            lastReadAt: lastReadAt,
            sourceModified: sourceModified,
            indexVersion: indexVersion,
            tagConfidence: tagConfidence,
            tagReason: tagReason,
            tagVocabVersion: tagVocabVersion,
            tagReviewPending: tagReviewPending,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BooksTable, Book>(table),
                    $$BooksTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {chaptersRefs = false,
              bookTagsRefs = false,
              freeTagsRefs = false,
              readingProgressEntriesRefs = false,
              duplicateLinksRefs = false,
              canonicalDuplicateLinks = false,
              tagJobsRefs = false,
              bookImagesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (chaptersRefs) db.chapters,
                if (bookTagsRefs) db.bookTags,
                if (freeTagsRefs) db.freeTags,
                if (readingProgressEntriesRefs) db.readingProgressEntries,
                if (duplicateLinksRefs) db.duplicateLinks,
                if (canonicalDuplicateLinks) db.duplicateLinks,
                if (tagJobsRefs) db.tagJobs,
                if (bookImagesRefs) db.bookImages
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (chaptersRefs)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            Chapter, $ChaptersTable>(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._chaptersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0).chaptersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'book_id',
                        typedResults: items),
                  if (bookTagsRefs)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            BookTag, $BookTagsTable>(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._bookTagsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0).bookTagsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'book_id',
                        typedResults: items),
                  if (freeTagsRefs)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            FreeTag, $FreeTagsTable>(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._freeTagsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0).freeTagsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'book_id',
                        typedResults: items),
                  if (readingProgressEntriesRefs)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            ReadingProgressEntry, $ReadingProgressEntriesTable>(
                        currentTable: table,
                        referencedTable: $$BooksTableReferences
                            ._readingProgressEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .readingProgressEntriesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'book_id',
                        typedResults: items),
                  if (duplicateLinksRefs)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            DuplicateLink, $DuplicateLinksTable>(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._duplicateLinksRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .duplicateLinksRefs,
                        currentColumn: 'id',
                        referencedColumn: 'book_id',
                        typedResults: items),
                  if (canonicalDuplicateLinks)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            DuplicateLink, $DuplicateLinksTable>(
                        currentTable: table,
                        referencedTable: $$BooksTableReferences
                            ._canonicalDuplicateLinksTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .canonicalDuplicateLinks,
                        currentColumn: 'id',
                        referencedColumn: 'canonical_id',
                        typedResults: items),
                  if (tagJobsRefs)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            TagJob, $TagJobsTable>(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._tagJobsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0).tagJobsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'book_id',
                        typedResults: items),
                  if (bookImagesRefs)
                    await $_getPrefetchedDataByColumns<Book, $BooksTable,
                            BookImage, $BookImagesTable>(
                        currentTable: table,
                        referencedTable:
                            $$BooksTableReferences._bookImagesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$BooksTableReferences(db, table, p0)
                                .bookImagesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'book_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$BooksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BooksTable,
    Book,
    $$BooksTableFilterComposer,
    $$BooksTableOrderingComposer,
    $$BooksTableAnnotationComposer,
    $$BooksTableCreateCompanionBuilder,
    $$BooksTableUpdateCompanionBuilder,
    (Book, $$BooksTableReferences),
    Book,
    PrefetchHooks Function(
        {bool chaptersRefs,
        bool bookTagsRefs,
        bool freeTagsRefs,
        bool readingProgressEntriesRefs,
        bool duplicateLinksRefs,
        bool canonicalDuplicateLinks,
        bool tagJobsRefs,
        bool bookImagesRefs})>;
typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  required int bookId,
  required int idx,
  required String title,
  Value<int> charStart,
  Value<int> charEnd,
  required int byteStart,
  required int byteEnd,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  Value<int> bookId,
  Value<int> idx,
  Value<String> title,
  Value<int> charStart,
  Value<int> charEnd,
  Value<int> byteStart,
  Value<int> byteEnd,
});

final class $$ChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $ChaptersTable, Chapter> {
  $$ChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('chapters__book_id__books__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get idx => $composableBuilder(
      column: $table.idx, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get charStart => $composableBuilder(
      column: $table.charStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get charEnd => $composableBuilder(
      column: $table.charEnd, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get byteStart => $composableBuilder(
      column: $table.byteStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get byteEnd => $composableBuilder(
      column: $table.byteEnd, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get idx => $composableBuilder(
      column: $table.idx, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get charStart => $composableBuilder(
      column: $table.charStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get charEnd => $composableBuilder(
      column: $table.charEnd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get byteStart => $composableBuilder(
      column: $table.byteStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get byteEnd => $composableBuilder(
      column: $table.byteEnd, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get idx =>
      $composableBuilder(column: $table.idx, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get charStart =>
      $composableBuilder(column: $table.charStart, builder: (column) => column);

  GeneratedColumn<int> get charEnd =>
      $composableBuilder(column: $table.charEnd, builder: (column) => column);

  GeneratedColumn<int> get byteStart =>
      $composableBuilder(column: $table.byteStart, builder: (column) => column);

  GeneratedColumn<int> get byteEnd =>
      $composableBuilder(column: $table.byteEnd, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ChaptersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChaptersTable,
    Chapter,
    $$ChaptersTableFilterComposer,
    $$ChaptersTableOrderingComposer,
    $$ChaptersTableAnnotationComposer,
    $$ChaptersTableCreateCompanionBuilder,
    $$ChaptersTableUpdateCompanionBuilder,
    (Chapter, $$ChaptersTableReferences),
    Chapter,
    PrefetchHooks Function({bool bookId})> {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> bookId = const Value.absent(),
            Value<int> idx = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> charStart = const Value.absent(),
            Value<int> charEnd = const Value.absent(),
            Value<int> byteStart = const Value.absent(),
            Value<int> byteEnd = const Value.absent(),
          }) =>
              ChaptersCompanion(
            id: id,
            bookId: bookId,
            idx: idx,
            title: title,
            charStart: charStart,
            charEnd: charEnd,
            byteStart: byteStart,
            byteEnd: byteEnd,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int bookId,
            required int idx,
            required String title,
            Value<int> charStart = const Value.absent(),
            Value<int> charEnd = const Value.absent(),
            required int byteStart,
            required int byteEnd,
          }) =>
              ChaptersCompanion.insert(
            id: id,
            bookId: bookId,
            idx: idx,
            title: title,
            charStart: charStart,
            charEnd: charEnd,
            byteStart: byteStart,
            byteEnd: byteEnd,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ChaptersTable, Chapter>(table),
                    $$ChaptersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $$ChaptersTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$ChaptersTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ChaptersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChaptersTable,
    Chapter,
    $$ChaptersTableFilterComposer,
    $$ChaptersTableOrderingComposer,
    $$ChaptersTableAnnotationComposer,
    $$ChaptersTableCreateCompanionBuilder,
    $$ChaptersTableUpdateCompanionBuilder,
    (Chapter, $$ChaptersTableReferences),
    Chapter,
    PrefetchHooks Function({bool bookId})>;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  Value<int> id,
  required String name,
  required String layer,
  Value<bool> deprecated,
  required String vocabVersion,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> layer,
  Value<bool> deprecated,
  Value<String> vocabVersion,
});

final class $$TagsTableReferences
    extends BaseReferences<_$AppDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookTagsTable, List<BookTag>> _bookTagsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.bookTags,
          aliasName: 'tags__id__book_tags__tag_id');

  $$BookTagsTableProcessedTableManager get bookTagsRefs {
    final manager = $$BookTagsTableTableManager($_db, $_db.bookTags)
        .filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookTagsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$TagsTableFilterComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get layer => $composableBuilder(
      column: $table.layer, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deprecated => $composableBuilder(
      column: $table.deprecated, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vocabVersion => $composableBuilder(
      column: $table.vocabVersion, builder: (column) => ColumnFilters(column));

  Expression<bool> bookTagsRefs(
      Expression<bool> Function($$BookTagsTableFilterComposer f) f) {
    final $$BookTagsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookTags,
        getReferencedColumn: (t) => t.tagId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookTagsTableFilterComposer(
              $db: $db,
              $table: $db.bookTags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$TagsTableOrderingComposer extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get layer => $composableBuilder(
      column: $table.layer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deprecated => $composableBuilder(
      column: $table.deprecated, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vocabVersion => $composableBuilder(
      column: $table.vocabVersion,
      builder: (column) => ColumnOrderings(column));
}

class $$TagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get layer =>
      $composableBuilder(column: $table.layer, builder: (column) => column);

  GeneratedColumn<bool> get deprecated => $composableBuilder(
      column: $table.deprecated, builder: (column) => column);

  GeneratedColumn<String> get vocabVersion => $composableBuilder(
      column: $table.vocabVersion, builder: (column) => column);

  Expression<T> bookTagsRefs<T extends Object>(
      Expression<T> Function($$BookTagsTableAnnotationComposer a) f) {
    final $$BookTagsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.bookTags,
        getReferencedColumn: (t) => t.tagId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BookTagsTableAnnotationComposer(
              $db: $db,
              $table: $db.bookTags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$TagsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TagsTable,
    Tag,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (Tag, $$TagsTableReferences),
    Tag,
    PrefetchHooks Function({bool bookTagsRefs})> {
  $$TagsTableTableManager(_$AppDatabase db, $TagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> layer = const Value.absent(),
            Value<bool> deprecated = const Value.absent(),
            Value<String> vocabVersion = const Value.absent(),
          }) =>
              TagsCompanion(
            id: id,
            name: name,
            layer: layer,
            deprecated: deprecated,
            vocabVersion: vocabVersion,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String layer,
            Value<bool> deprecated = const Value.absent(),
            required String vocabVersion,
          }) =>
              TagsCompanion.insert(
            id: id,
            name: name,
            layer: layer,
            deprecated: deprecated,
            vocabVersion: vocabVersion,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TagsTable, Tag>(table),
                    $$TagsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookTagsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (bookTagsRefs) db.bookTags],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bookTagsRefs)
                    await $_getPrefetchedDataByColumns<Tag, $TagsTable, BookTag,
                            $BookTagsTable>(
                        currentTable: table,
                        referencedTable:
                            $$TagsTableReferences._bookTagsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$TagsTableReferences(db, table, p0).bookTagsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'tag_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$TagsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TagsTable,
    Tag,
    $$TagsTableFilterComposer,
    $$TagsTableOrderingComposer,
    $$TagsTableAnnotationComposer,
    $$TagsTableCreateCompanionBuilder,
    $$TagsTableUpdateCompanionBuilder,
    (Tag, $$TagsTableReferences),
    Tag,
    PrefetchHooks Function({bool bookTagsRefs})>;
typedef $$BookTagsTableCreateCompanionBuilder = BookTagsCompanion Function({
  required int bookId,
  required int tagId,
  required String source,
  required double confidence,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$BookTagsTableUpdateCompanionBuilder = BookTagsCompanion Function({
  Value<int> bookId,
  Value<int> tagId,
  Value<String> source,
  Value<double> confidence,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$BookTagsTableReferences
    extends BaseReferences<_$AppDatabase, $BookTagsTable, BookTag> {
  $$BookTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('book_tags__book_id__books__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $TagsTable _tagIdTable(_$AppDatabase db) =>
      db.tags.createAlias('book_tags__tag_id__tags__id');

  $$TagsTableProcessedTableManager get tagId {
    final $_column = $_itemColumn<int>('tag_id')!;

    final manager = $$TagsTableTableManager($_db, $_db.tags)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BookTagsTableFilterComposer
    extends Composer<_$AppDatabase, $BookTagsTable> {
  $$BookTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.tagId,
        referencedTable: $db.tags,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TagsTableFilterComposer(
              $db: $db,
              $table: $db.tags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $BookTagsTable> {
  $$BookTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.tagId,
        referencedTable: $db.tags,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TagsTableOrderingComposer(
              $db: $db,
              $table: $db.tags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookTagsTable> {
  $$BookTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
      column: $table.confidence, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.tagId,
        referencedTable: $db.tags,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TagsTableAnnotationComposer(
              $db: $db,
              $table: $db.tags,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookTagsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BookTagsTable,
    BookTag,
    $$BookTagsTableFilterComposer,
    $$BookTagsTableOrderingComposer,
    $$BookTagsTableAnnotationComposer,
    $$BookTagsTableCreateCompanionBuilder,
    $$BookTagsTableUpdateCompanionBuilder,
    (BookTag, $$BookTagsTableReferences),
    BookTag,
    PrefetchHooks Function({bool bookId, bool tagId})> {
  $$BookTagsTableTableManager(_$AppDatabase db, $BookTagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            Value<int> tagId = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<double> confidence = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BookTagsCompanion(
            bookId: bookId,
            tagId: tagId,
            source: source,
            confidence: confidence,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int bookId,
            required int tagId,
            required String source,
            required double confidence,
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              BookTagsCompanion.insert(
            bookId: bookId,
            tagId: tagId,
            source: source,
            confidence: confidence,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BookTagsTable, BookTag>(table),
                    $$BookTagsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $$BookTagsTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$BookTagsTableReferences._bookIdTable(db).id,
                  ) as T;
                }
                if (tagId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.tagId,
                    referencedTable: $$BookTagsTableReferences._tagIdTable(db),
                    referencedColumn:
                        $$BookTagsTableReferences._tagIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$BookTagsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BookTagsTable,
    BookTag,
    $$BookTagsTableFilterComposer,
    $$BookTagsTableOrderingComposer,
    $$BookTagsTableAnnotationComposer,
    $$BookTagsTableCreateCompanionBuilder,
    $$BookTagsTableUpdateCompanionBuilder,
    (BookTag, $$BookTagsTableReferences),
    BookTag,
    PrefetchHooks Function({bool bookId, bool tagId})>;
typedef $$FreeTagsTableCreateCompanionBuilder = FreeTagsCompanion Function({
  required int bookId,
  required String name,
  Value<int> rowid,
});
typedef $$FreeTagsTableUpdateCompanionBuilder = FreeTagsCompanion Function({
  Value<int> bookId,
  Value<String> name,
  Value<int> rowid,
});

final class $$FreeTagsTableReferences
    extends BaseReferences<_$AppDatabase, $FreeTagsTable, FreeTag> {
  $$FreeTagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('free_tags__book_id__books__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$FreeTagsTableFilterComposer
    extends Composer<_$AppDatabase, $FreeTagsTable> {
  $$FreeTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FreeTagsTableOrderingComposer
    extends Composer<_$AppDatabase, $FreeTagsTable> {
  $$FreeTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FreeTagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FreeTagsTable> {
  $$FreeTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FreeTagsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FreeTagsTable,
    FreeTag,
    $$FreeTagsTableFilterComposer,
    $$FreeTagsTableOrderingComposer,
    $$FreeTagsTableAnnotationComposer,
    $$FreeTagsTableCreateCompanionBuilder,
    $$FreeTagsTableUpdateCompanionBuilder,
    (FreeTag, $$FreeTagsTableReferences),
    FreeTag,
    PrefetchHooks Function({bool bookId})> {
  $$FreeTagsTableTableManager(_$AppDatabase db, $FreeTagsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FreeTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FreeTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FreeTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              FreeTagsCompanion(
            bookId: bookId,
            name: name,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int bookId,
            required String name,
            Value<int> rowid = const Value.absent(),
          }) =>
              FreeTagsCompanion.insert(
            bookId: bookId,
            name: name,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$FreeTagsTable, FreeTag>(table),
                    $$FreeTagsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $$FreeTagsTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$FreeTagsTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$FreeTagsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FreeTagsTable,
    FreeTag,
    $$FreeTagsTableFilterComposer,
    $$FreeTagsTableOrderingComposer,
    $$FreeTagsTableAnnotationComposer,
    $$FreeTagsTableCreateCompanionBuilder,
    $$FreeTagsTableUpdateCompanionBuilder,
    (FreeTag, $$FreeTagsTableReferences),
    FreeTag,
    PrefetchHooks Function({bool bookId})>;
typedef $$ReadingProgressEntriesTableCreateCompanionBuilder
    = ReadingProgressEntriesCompanion Function({
  Value<int> bookId,
  required int chapterIdx,
  required int charOffset,
  Value<String?> anchorChapterTitle,
  Value<String?> anchorText,
  required DateTime updatedAt,
});
typedef $$ReadingProgressEntriesTableUpdateCompanionBuilder
    = ReadingProgressEntriesCompanion Function({
  Value<int> bookId,
  Value<int> chapterIdx,
  Value<int> charOffset,
  Value<String?> anchorChapterTitle,
  Value<String?> anchorText,
  Value<DateTime> updatedAt,
});

final class $$ReadingProgressEntriesTableReferences extends BaseReferences<
    _$AppDatabase, $ReadingProgressEntriesTable, ReadingProgressEntry> {
  $$ReadingProgressEntriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('reading_progress_entries__book_id__books__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ReadingProgressEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ReadingProgressEntriesTable> {
  $$ReadingProgressEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get chapterIdx => $composableBuilder(
      column: $table.chapterIdx, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get charOffset => $composableBuilder(
      column: $table.charOffset, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get anchorChapterTitle => $composableBuilder(
      column: $table.anchorChapterTitle,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get anchorText => $composableBuilder(
      column: $table.anchorText, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadingProgressEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReadingProgressEntriesTable> {
  $$ReadingProgressEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get chapterIdx => $composableBuilder(
      column: $table.chapterIdx, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get charOffset => $composableBuilder(
      column: $table.charOffset, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get anchorChapterTitle => $composableBuilder(
      column: $table.anchorChapterTitle,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get anchorText => $composableBuilder(
      column: $table.anchorText, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadingProgressEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReadingProgressEntriesTable> {
  $$ReadingProgressEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get chapterIdx => $composableBuilder(
      column: $table.chapterIdx, builder: (column) => column);

  GeneratedColumn<int> get charOffset => $composableBuilder(
      column: $table.charOffset, builder: (column) => column);

  GeneratedColumn<String> get anchorChapterTitle => $composableBuilder(
      column: $table.anchorChapterTitle, builder: (column) => column);

  GeneratedColumn<String> get anchorText => $composableBuilder(
      column: $table.anchorText, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ReadingProgressEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ReadingProgressEntriesTable,
    ReadingProgressEntry,
    $$ReadingProgressEntriesTableFilterComposer,
    $$ReadingProgressEntriesTableOrderingComposer,
    $$ReadingProgressEntriesTableAnnotationComposer,
    $$ReadingProgressEntriesTableCreateCompanionBuilder,
    $$ReadingProgressEntriesTableUpdateCompanionBuilder,
    (ReadingProgressEntry, $$ReadingProgressEntriesTableReferences),
    ReadingProgressEntry,
    PrefetchHooks Function({bool bookId})> {
  $$ReadingProgressEntriesTableTableManager(
      _$AppDatabase db, $ReadingProgressEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingProgressEntriesTableFilterComposer(
                  $db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingProgressEntriesTableOrderingComposer(
                  $db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingProgressEntriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            Value<int> chapterIdx = const Value.absent(),
            Value<int> charOffset = const Value.absent(),
            Value<String?> anchorChapterTitle = const Value.absent(),
            Value<String?> anchorText = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              ReadingProgressEntriesCompanion(
            bookId: bookId,
            chapterIdx: chapterIdx,
            charOffset: charOffset,
            anchorChapterTitle: anchorChapterTitle,
            anchorText: anchorText,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            required int chapterIdx,
            required int charOffset,
            Value<String?> anchorChapterTitle = const Value.absent(),
            Value<String?> anchorText = const Value.absent(),
            required DateTime updatedAt,
          }) =>
              ReadingProgressEntriesCompanion.insert(
            bookId: bookId,
            chapterIdx: chapterIdx,
            charOffset: charOffset,
            anchorChapterTitle: anchorChapterTitle,
            anchorText: anchorText,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ReadingProgressEntriesTable,
                        ReadingProgressEntry>(table),
                    $$ReadingProgressEntriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $$ReadingProgressEntriesTableReferences
                        ._bookIdTable(db),
                    referencedColumn: $$ReadingProgressEntriesTableReferences
                        ._bookIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ReadingProgressEntriesTableProcessedTableManager
    = ProcessedTableManager<
        _$AppDatabase,
        $ReadingProgressEntriesTable,
        ReadingProgressEntry,
        $$ReadingProgressEntriesTableFilterComposer,
        $$ReadingProgressEntriesTableOrderingComposer,
        $$ReadingProgressEntriesTableAnnotationComposer,
        $$ReadingProgressEntriesTableCreateCompanionBuilder,
        $$ReadingProgressEntriesTableUpdateCompanionBuilder,
        (ReadingProgressEntry, $$ReadingProgressEntriesTableReferences),
        ReadingProgressEntry,
        PrefetchHooks Function({bool bookId})>;
typedef $$DuplicateLinksTableCreateCompanionBuilder = DuplicateLinksCompanion
    Function({
  required int bookId,
  required int canonicalId,
  required String matchType,
  required double similarity,
  required int confirmed,
  Value<int> rowid,
});
typedef $$DuplicateLinksTableUpdateCompanionBuilder = DuplicateLinksCompanion
    Function({
  Value<int> bookId,
  Value<int> canonicalId,
  Value<String> matchType,
  Value<double> similarity,
  Value<int> confirmed,
  Value<int> rowid,
});

final class $$DuplicateLinksTableReferences
    extends BaseReferences<_$AppDatabase, $DuplicateLinksTable, DuplicateLink> {
  $$DuplicateLinksTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('duplicate_links__book_id__books__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $BooksTable _canonicalIdTable(_$AppDatabase db) =>
      db.books.createAlias('duplicate_links__canonical_id__books__id');

  $$BooksTableProcessedTableManager get canonicalId {
    final $_column = $_itemColumn<int>('canonical_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_canonicalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DuplicateLinksTableFilterComposer
    extends Composer<_$AppDatabase, $DuplicateLinksTable> {
  $$DuplicateLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get matchType => $composableBuilder(
      column: $table.matchType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get similarity => $composableBuilder(
      column: $table.similarity, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get confirmed => $composableBuilder(
      column: $table.confirmed, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BooksTableFilterComposer get canonicalId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.canonicalId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DuplicateLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $DuplicateLinksTable> {
  $$DuplicateLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get matchType => $composableBuilder(
      column: $table.matchType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get similarity => $composableBuilder(
      column: $table.similarity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get confirmed => $composableBuilder(
      column: $table.confirmed, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BooksTableOrderingComposer get canonicalId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.canonicalId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DuplicateLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DuplicateLinksTable> {
  $$DuplicateLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get matchType =>
      $composableBuilder(column: $table.matchType, builder: (column) => column);

  GeneratedColumn<double> get similarity => $composableBuilder(
      column: $table.similarity, builder: (column) => column);

  GeneratedColumn<int> get confirmed =>
      $composableBuilder(column: $table.confirmed, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$BooksTableAnnotationComposer get canonicalId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.canonicalId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DuplicateLinksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DuplicateLinksTable,
    DuplicateLink,
    $$DuplicateLinksTableFilterComposer,
    $$DuplicateLinksTableOrderingComposer,
    $$DuplicateLinksTableAnnotationComposer,
    $$DuplicateLinksTableCreateCompanionBuilder,
    $$DuplicateLinksTableUpdateCompanionBuilder,
    (DuplicateLink, $$DuplicateLinksTableReferences),
    DuplicateLink,
    PrefetchHooks Function({bool bookId, bool canonicalId})> {
  $$DuplicateLinksTableTableManager(
      _$AppDatabase db, $DuplicateLinksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuplicateLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DuplicateLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DuplicateLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            Value<int> canonicalId = const Value.absent(),
            Value<String> matchType = const Value.absent(),
            Value<double> similarity = const Value.absent(),
            Value<int> confirmed = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DuplicateLinksCompanion(
            bookId: bookId,
            canonicalId: canonicalId,
            matchType: matchType,
            similarity: similarity,
            confirmed: confirmed,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int bookId,
            required int canonicalId,
            required String matchType,
            required double similarity,
            required int confirmed,
            Value<int> rowid = const Value.absent(),
          }) =>
              DuplicateLinksCompanion.insert(
            bookId: bookId,
            canonicalId: canonicalId,
            matchType: matchType,
            similarity: similarity,
            confirmed: confirmed,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DuplicateLinksTable, DuplicateLink>(table),
                    $$DuplicateLinksTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false, canonicalId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $$DuplicateLinksTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$DuplicateLinksTableReferences._bookIdTable(db).id,
                  ) as T;
                }
                if (canonicalId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.canonicalId,
                    referencedTable:
                        $$DuplicateLinksTableReferences._canonicalIdTable(db),
                    referencedColumn: $$DuplicateLinksTableReferences
                        ._canonicalIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DuplicateLinksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DuplicateLinksTable,
    DuplicateLink,
    $$DuplicateLinksTableFilterComposer,
    $$DuplicateLinksTableOrderingComposer,
    $$DuplicateLinksTableAnnotationComposer,
    $$DuplicateLinksTableCreateCompanionBuilder,
    $$DuplicateLinksTableUpdateCompanionBuilder,
    (DuplicateLink, $$DuplicateLinksTableReferences),
    DuplicateLink,
    PrefetchHooks Function({bool bookId, bool canonicalId})>;
typedef $$TagJobsTableCreateCompanionBuilder = TagJobsCompanion Function({
  Value<int> id,
  required int bookId,
  required String status,
  Value<int> attempts,
  Value<String?> lastError,
  required DateTime createdAt,
});
typedef $$TagJobsTableUpdateCompanionBuilder = TagJobsCompanion Function({
  Value<int> id,
  Value<int> bookId,
  Value<String> status,
  Value<int> attempts,
  Value<String?> lastError,
  Value<DateTime> createdAt,
});

final class $$TagJobsTableReferences
    extends BaseReferences<_$AppDatabase, $TagJobsTable, TagJob> {
  $$TagJobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('tag_jobs__book_id__books__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$TagJobsTableFilterComposer
    extends Composer<_$AppDatabase, $TagJobsTable> {
  $$TagJobsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TagJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $TagJobsTable> {
  $$TagJobsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TagJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TagJobsTable> {
  $$TagJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$TagJobsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TagJobsTable,
    TagJob,
    $$TagJobsTableFilterComposer,
    $$TagJobsTableOrderingComposer,
    $$TagJobsTableAnnotationComposer,
    $$TagJobsTableCreateCompanionBuilder,
    $$TagJobsTableUpdateCompanionBuilder,
    (TagJob, $$TagJobsTableReferences),
    TagJob,
    PrefetchHooks Function({bool bookId})> {
  $$TagJobsTableTableManager(_$AppDatabase db, $TagJobsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> bookId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              TagJobsCompanion(
            id: id,
            bookId: bookId,
            status: status,
            attempts: attempts,
            lastError: lastError,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int bookId,
            required String status,
            Value<int> attempts = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required DateTime createdAt,
          }) =>
              TagJobsCompanion.insert(
            id: id,
            bookId: bookId,
            status: status,
            attempts: attempts,
            lastError: lastError,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TagJobsTable, TagJob>(table),
                    $$TagJobsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable: $$TagJobsTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$TagJobsTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$TagJobsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TagJobsTable,
    TagJob,
    $$TagJobsTableFilterComposer,
    $$TagJobsTableOrderingComposer,
    $$TagJobsTableAnnotationComposer,
    $$TagJobsTableCreateCompanionBuilder,
    $$TagJobsTableUpdateCompanionBuilder,
    (TagJob, $$TagJobsTableReferences),
    TagJob,
    PrefetchHooks Function({bool bookId})>;
typedef $$BookImagesTableCreateCompanionBuilder = BookImagesCompanion Function({
  required int bookId,
  required String src,
  required String filePath,
  required int width,
  required int height,
  Value<int> rowid,
});
typedef $$BookImagesTableUpdateCompanionBuilder = BookImagesCompanion Function({
  Value<int> bookId,
  Value<String> src,
  Value<String> filePath,
  Value<int> width,
  Value<int> height,
  Value<int> rowid,
});

final class $$BookImagesTableReferences
    extends BaseReferences<_$AppDatabase, $BookImagesTable, BookImage> {
  $$BookImagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BooksTable _bookIdTable(_$AppDatabase db) =>
      db.books.createAlias('book_images__book_id__books__id');

  $$BooksTableProcessedTableManager get bookId {
    final $_column = $_itemColumn<int>('book_id')!;

    final manager = $$BooksTableTableManager($_db, $_db.books)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bookIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$BookImagesTableFilterComposer
    extends Composer<_$AppDatabase, $BookImagesTable> {
  $$BookImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get src => $composableBuilder(
      column: $table.src, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnFilters(column));

  $$BooksTableFilterComposer get bookId {
    final $$BooksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableFilterComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookImagesTableOrderingComposer
    extends Composer<_$AppDatabase, $BookImagesTable> {
  $$BookImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get src => $composableBuilder(
      column: $table.src, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(
      column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get width => $composableBuilder(
      column: $table.width, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get height => $composableBuilder(
      column: $table.height, builder: (column) => ColumnOrderings(column));

  $$BooksTableOrderingComposer get bookId {
    final $$BooksTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableOrderingComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookImagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BookImagesTable> {
  $$BookImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get src =>
      $composableBuilder(column: $table.src, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  $$BooksTableAnnotationComposer get bookId {
    final $$BooksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.bookId,
        referencedTable: $db.books,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$BooksTableAnnotationComposer(
              $db: $db,
              $table: $db.books,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$BookImagesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BookImagesTable,
    BookImage,
    $$BookImagesTableFilterComposer,
    $$BookImagesTableOrderingComposer,
    $$BookImagesTableAnnotationComposer,
    $$BookImagesTableCreateCompanionBuilder,
    $$BookImagesTableUpdateCompanionBuilder,
    (BookImage, $$BookImagesTableReferences),
    BookImage,
    PrefetchHooks Function({bool bookId})> {
  $$BookImagesTableTableManager(_$AppDatabase db, $BookImagesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> bookId = const Value.absent(),
            Value<String> src = const Value.absent(),
            Value<String> filePath = const Value.absent(),
            Value<int> width = const Value.absent(),
            Value<int> height = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BookImagesCompanion(
            bookId: bookId,
            src: src,
            filePath: filePath,
            width: width,
            height: height,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required int bookId,
            required String src,
            required String filePath,
            required int width,
            required int height,
            Value<int> rowid = const Value.absent(),
          }) =>
              BookImagesCompanion.insert(
            bookId: bookId,
            src: src,
            filePath: filePath,
            width: width,
            height: height,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$BookImagesTable, BookImage>(table),
                    $$BookImagesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({bookId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (bookId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.bookId,
                    referencedTable:
                        $$BookImagesTableReferences._bookIdTable(db),
                    referencedColumn:
                        $$BookImagesTableReferences._bookIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$BookImagesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BookImagesTable,
    BookImage,
    $$BookImagesTableFilterComposer,
    $$BookImagesTableOrderingComposer,
    $$BookImagesTableAnnotationComposer,
    $$BookImagesTableCreateCompanionBuilder,
    $$BookImagesTableUpdateCompanionBuilder,
    (BookImage, $$BookImagesTableReferences),
    BookImage,
    PrefetchHooks Function({bool bookId})>;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SettingsTable,
    Setting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
    Setting,
    PrefetchHooks Function()> {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SettingsCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SettingsTable, Setting>(table),
                    BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SettingsTable,
    Setting,
    $$SettingsTableFilterComposer,
    $$SettingsTableOrderingComposer,
    $$SettingsTableAnnotationComposer,
    $$SettingsTableCreateCompanionBuilder,
    $$SettingsTableUpdateCompanionBuilder,
    (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
    Setting,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BooksTableTableManager get books =>
      $$BooksTableTableManager(_db, _db.books);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$BookTagsTableTableManager get bookTags =>
      $$BookTagsTableTableManager(_db, _db.bookTags);
  $$FreeTagsTableTableManager get freeTags =>
      $$FreeTagsTableTableManager(_db, _db.freeTags);
  $$ReadingProgressEntriesTableTableManager get readingProgressEntries =>
      $$ReadingProgressEntriesTableTableManager(
          _db, _db.readingProgressEntries);
  $$DuplicateLinksTableTableManager get duplicateLinks =>
      $$DuplicateLinksTableTableManager(_db, _db.duplicateLinks);
  $$TagJobsTableTableManager get tagJobs =>
      $$TagJobsTableTableManager(_db, _db.tagJobs);
  $$BookImagesTableTableManager get bookImages =>
      $$BookImagesTableTableManager(_db, _db.bookImages);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
