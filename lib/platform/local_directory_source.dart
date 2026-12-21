import 'dart:io';
import 'dart:typed_data';

import '../core/import/file_source.dart';

/// 基于本地文件系统的 [FileSource]，用于 Android 授权后的 Download 目录与桌面端目录。
class LocalDirectorySource implements FileSource {
  const LocalDirectorySource(this.rootPath, {this.maxDepth = 8});

  final String rootPath;
  final int maxDepth;

  @override
  Future<List<SourceFile>> list() async {
    final root = Directory(rootPath);
    if (!await root.exists()) {
      throw StateError('目录不存在：$rootPath');
    }
    final out = <SourceFile>[];
    await _walk(root, out, 0);
    return out;
  }

  Future<void> _walk(Directory dir, List<SourceFile> out, int depth) async {
    if (depth > maxDepth) return;
    List<FileSystemEntity> entries;
    try {
      entries = await dir.list(followLinks: false).toList();
    } on FileSystemException {
      // 跳过无权限或系统受保护子目录，不中断整个 Download 扫描
      return;
    }
    for (final entity in entries) {
      final name = _baseName(entity.path);
      if (name.startsWith('.')) continue;
      if (entity is Directory) {
        await _walk(entity, out, depth + 1);
      } else if (entity is File && name.toLowerCase().endsWith('.txt')) {
        try {
          final stat = await entity.stat();
          out.add(
            SourceFile(
              displayPath: entity.path,
              sizeBytes: stat.size,
              modified: stat.modified,
            ),
          );
        } on FileSystemException {
          continue;
        }
      }
    }
  }

  @override
  Future<Uint8List> readBytes(SourceFile file) async {
    return File(file.displayPath).readAsBytes();
  }

  static String _baseName(String path) {
    final normalized = path.replaceAll('\\', '/');
    final idx = normalized.lastIndexOf('/');
    return idx >= 0 ? normalized.substring(idx + 1) : normalized;
  }
}
