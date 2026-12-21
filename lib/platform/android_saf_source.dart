import 'dart:typed_data';

import '../core/import/file_source.dart';
import 'saf_bridge.dart';

/// 用 Android SAF 实现的 [FileSource]。
class AndroidSafSource implements FileSource {
  const AndroidSafSource(this.treeUri);

  final String treeUri;

  @override
  Future<List<SourceFile>> list() async {
    final rows = await SafBridge.scan(treeUri);
    return [
      for (final row in rows)
        SourceFile(
          displayPath: (row['name'] as String?) ?? '未命名.txt',
          uri: row['uri'] as String?,
          sizeBytes: (row['size'] as num?)?.toInt() ?? 0,
          modified: _toDate(row['modified']),
        ),
    ];
  }

  @override
  Future<Uint8List> readBytes(SourceFile file) {
    final uri = file.uri;
    if (uri == null) {
      throw StateError('缺少 SAF URI：${file.displayPath}');
    }
    return SafBridge.readBytes(uri);
  }

  static DateTime? _toDate(Object? millis) {
    final v = (millis as num?)?.toInt() ?? 0;
    if (v <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(v);
  }
}

/// Android SAF 目录选择器实现，供 `main.dart` 通过 Riverpod 注入。
class AndroidSafDirectoryPicker implements DirectoryPicker {
  const AndroidSafDirectoryPicker();

  @override
  Future<String?> savedDirectory() => SafBridge.savedDirectory();

  @override
  Future<String?> pickDirectory() => SafBridge.pickDirectory();

  @override
  FileSource openSource(String directoryId) => AndroidSafSource(directoryId);
}
