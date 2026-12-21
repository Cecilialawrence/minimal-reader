import 'package:flutter/services.dart';

/// Android SAF 的 MethodChannel 封装。
///
/// 对应原生侧 `MainActivity.kt`。只有 Android 有实现；桌面端走本地文件。
class SafBridge {
  SafBridge._();

  static const MethodChannel _channel = MethodChannel('minimal_reader/saf');

  /// 弹出系统目录选择器。返回持久授权的 URI；用户取消返回 null。
  static Future<String?> pickDirectory() =>
      _channel.invokeMethod<String>('pickDirectory');

  /// 上次授权的目录（可能是 SAF URI，也可能是本地 Download 路径）。
  static Future<String?> savedDirectory() =>
      _channel.invokeMethod<String>('savedDirectory');

  /// 保存上次扫描的目录标识。
  static Future<void> saveDirectory(String directoryId) async {
    await _channel.invokeMethod<void>('saveDirectory', {'uri': directoryId});
  }

  static Future<void> clearDirectory() async {
    await _channel.invokeMethod<void>('clearDirectory');
  }

  /// 是否已拥有访问本地公共目录（如 Download）的权限。
  static Future<bool> hasAllFilesPermission() async {
    final granted =
        await _channel.invokeMethod<bool>('hasAllFilesPermission');
    return granted ?? false;
  }

  /// 跳转系统设置或弹窗请求所有文件访问权限，返回是否授权成功。
  static Future<bool> requestAllFilesPermission() async {
    final granted =
        await _channel.invokeMethod<bool>('requestAllFilesPermission');
    return granted ?? false;
  }

  /// 获取系统公共 Download 目录路径（如 `/storage/emulated/0/Download`）。
  static Future<String?> downloadDirectoryPath() =>
      _channel.invokeMethod<String>('downloadDirectoryPath');

  /// 递归扫描目录树，只返回 .txt。
  static Future<List<Map<Object?, Object?>>> scan(String treeUri) async {
    final raw =
        await _channel.invokeMethod<List<Object?>>('scan', {'uri': treeUri});
    return (raw ?? const <Object?>[])
        .whereType<Map<Object?, Object?>>()
        .toList(growable: false);
  }

  static Future<Uint8List> readBytes(String uri) async {
    final bytes =
        await _channel.invokeMethod<Uint8List>('readBytes', {'uri': uri});
    if (bytes == null) {
      throw StateError('SAF 读取失败：$uri');
    }
    return bytes;
  }

  /// 按字节区间读取 `[offset, offset + length)`，用于大文件按章懒加载。
  static Future<Uint8List> readRange(String uri, int offset, int length) async {
    if (length <= 0) return Uint8List(0);
    final bytes = await _channel.invokeMethod<Uint8List>('readRange', {
      'uri': uri,
      'offset': offset,
      'length': length,
    });
    if (bytes == null) {
      throw StateError('SAF 区间读取失败：$uri ($offset+$length)');
    }
    return bytes;
  }
}
