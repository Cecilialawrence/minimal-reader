import 'dart:typed_data';

/// 平台无关的文件读取端口。
///
/// core 层只认这个接口，不 import flutter 也不 import platform：
/// - Android：由 SAF 实现（content:// URI + 持久授权）
/// - Windows：由本地文件实现（绝对路径）
abstract class FileSource {
  /// 列出当前书库范围内的候选文件。
  Future<List<SourceFile>> list();

  /// 读取整个文件的字节（用于导入阶段首次解析与哈希）。
  Future<Uint8List> readBytes(SourceFile file);
}

/// 平台无关的目录选择与来源创建端口，供 UI 层通过 Riverpod 注入。
abstract class DirectoryPicker {
  /// 上次持久授权的目录标识；无则返回 null。
  Future<String?> savedDirectory();

  /// 弹出目录选择器；用户取消返回 null。
  Future<String?> pickDirectory();

  /// 根据目录标识构造对应的 [FileSource]。
  FileSource openSource(String directoryId);

  /// 是否支持直接扫描手机本地 Download 公共目录。
  bool get supportsDownloadDirectory => false;

  /// 当前是否已拥有访问本地公共目录的权限。
  Future<bool> hasAllFilesPermission() async => false;

  /// 申请访问本地公共目录的权限，返回是否授权成功。
  Future<bool> requestAllFilesPermission() async => false;

  /// 获取系统 Download 目录标识并记录为上次扫描目录；不可用返回 null。
  Future<String?> downloadDirectory() async => null;
}

/// 扫描到的一个候选文件。
class SourceFile {
  const SourceFile({
    required this.displayPath,
    required this.sizeBytes,
    this.uri,
    this.modified,
  });

  /// 人类可读的路径或显示名，用于 UI 与错误提示。
  final String displayPath;

  /// Android SAF 的持久 URI；桌面端为 null。
  final String? uri;

  final int sizeBytes;

  /// 源文件最后修改时间。用于增量扫描：uri + size + modified 都没变就不重读。
  final DateTime? modified;

  /// 增量扫描的稳定标识：优先用 URI，其次用路径。
  String get identity => uri ?? displayPath;

  String get lowerPath => displayPath.toLowerCase();

  bool get isTxt => lowerPath.endsWith('.txt');

  @override
  String toString() => 'SourceFile($identity, ${sizeBytes}B)';
}
