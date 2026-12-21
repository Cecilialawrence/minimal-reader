import 'dart:typed_data';

import '../core/import/file_source.dart';
import 'local_directory_source.dart';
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

/// Android 目录选择器实现，同时支持 SAF 文件夹与授权后的本地 Download 文件夹。
class AndroidSafDirectoryPicker implements DirectoryPicker {
  const AndroidSafDirectoryPicker();

  @override
  bool get supportsDownloadDirectory => true;

  @override
  Future<bool> hasAllFilesPermission() => SafBridge.hasAllFilesPermission();

  @override
  Future<bool> requestAllFilesPermission() =>
      SafBridge.requestAllFilesPermission();

  @override
  Future<String?> downloadDirectory() async {
    final path = await SafBridge.downloadDirectoryPath();
    if (path == null || path.isEmpty) return null;
    await SafBridge.saveDirectory(path);
    return path;
  }

  @override
  Future<String?> savedDirectory() => SafBridge.savedDirectory();

  @override
  Future<String?> pickDirectory() => SafBridge.pickDirectory();

  @override
  FileSource openSource(String directoryId) {
    if (directoryId.startsWith('content://')) {
      return AndroidSafSource(directoryId);
    }
    return LocalDirectorySource(directoryId);
  }
}
