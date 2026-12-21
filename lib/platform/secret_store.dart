import 'package:flutter/services.dart';

import '../core/tagging/secret_store.dart';

/// AndroidKeyStore (AES-256-GCM) 的 MethodChannel 封装，对应 `MainActivity.kt`。
class AndroidSecretStore implements SecretStore {
  const AndroidSecretStore();

  static const MethodChannel _channel = MethodChannel('minimal_reader/secrets');

  @override
  Future<String?> read(String key) =>
      _channel.invokeMethod<String>('read', {'key': key});

  @override
  Future<void> write(String key, String value) async {
    await _channel.invokeMethod<void>('write', {'key': key, 'value': value});
  }

  @override
  Future<void> delete(String key) async {
    await _channel.invokeMethod<void>('delete', {'key': key});
  }
}
