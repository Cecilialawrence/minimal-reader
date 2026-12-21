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

  /// 上次授权的目录（进程/设备重启后仍有效）。
  static Future<String?> savedDirectory() =>
      _channel.invokeMethod<String>('savedDirectory');

  static Future<void> clearDirectory() async {
    await _channel.invokeMethod<void>('clearDirectory');
  }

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
