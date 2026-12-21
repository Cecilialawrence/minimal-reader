/// 敏感配置（如 API Key）的本地加密存储抽象。
///
/// 定义在 `core/` 层以保持核心模块不依赖 Flutter/平台；
/// Android 端由 `lib/platform/secret_store.dart` 对接 AndroidKeyStore，
/// 测试与未启用平台安全存储的环境使用 [InMemorySecretStore]。
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// 进程内内存实现（供单测及无原生安全存储的环境使用，不落盘）。
class InMemorySecretStore implements SecretStore {
  InMemorySecretStore([Map<String, String>? initial])
      : _data = initial == null ? <String, String>{} : Map<String, String>.from(initial);

  final Map<String, String> _data;

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async {
    _data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _data.remove(key);
  }
}
