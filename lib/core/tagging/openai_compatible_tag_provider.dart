import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../data/vocab_loader.dart';
import 'prompt_builder.dart';
import 'tag_models.dart';
import 'tag_validator.dart';

/// 轻量 HTTP POST 响应（用于解耦传输层与离线单测）。
class HttpJsonResponse {
  const HttpJsonResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
}

typedef TagHttpPost = Future<HttpJsonResponse> Function(
  Uri uri,
  Map<String, String> headers,
  String body,
  Duration timeout,
);

typedef RetryDelayFn = Future<void> Function(Duration duration);

/// OpenAI 兼容打标提供方（默认指向 DeepSeek `deepseek-chat`）。
///
/// 使用 `dart:io` [HttpClient]，不引入额外第三方网络库；
/// - 超时 30s；
/// - 429 / 408 / 5xx / 网络抖动按 `1s / 2s / 4s` 指数退避重试；
/// - 401 / 403 鉴权错误立即抛出（不重试）；
/// - 所有异常信息强制经过 [sanitizeSecret] 脱敏，绝不泄露 API Key。
class OpenAiCompatibleTagProvider implements TagProvider {
  OpenAiCompatibleTagProvider({
    required this.config,
    required this.vocab,
    TagHttpPost? httpPost,
    this.timeout = const Duration(seconds: 30),
    this.retryDelays = const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ],
    RetryDelayFn? delay,
  })  : _httpPost = httpPost ?? _defaultHttpPost,
        _delay = delay ?? Future<void>.delayed;

  final TaggingConfig config;
  final VocabData vocab;
  final TagHttpPost _httpPost;
  final Duration timeout;
  final List<Duration> retryDelays;
  final RetryDelayFn _delay;

  @override
  String get id => 'openai_compatible:${config.normalizedModel}';

  @override
  Future<TaggingOutput> tag(TaggingInput input) async {
    final prompt = PromptBuilder.build(vocab, input);
    final payload = json.encode({
      'model': config.normalizedModel,
      'messages': [
        {'role': 'user', 'content': prompt},
      ],
      'response_format': {'type': 'json_object'},
      'temperature': 0.2,
      'max_tokens': 800,
    });
    final content = await _postChat(payload, delays: retryDelays, callTimeout: timeout);
    try {
      final map = TagValidator.parseJsonContent(content);
      return TagValidator.validate(map, vocab);
    } on FormatException catch (e) {
      throw TagProviderException(
        sanitizeSecret('模型返回 JSON 解析失败：${e.message}', config.apiKey),
        statusCode: 200,
        retryable: false,
      );
    }
  }

  /// 轻量连通性检查（供设置页「测试连接」按钮使用，不重试）。
  Future<void> testConnection({
    Duration callTimeout = const Duration(seconds: 15),
  }) async {
    final payload = json.encode({
      'model': config.normalizedModel,
      'messages': [
        {'role': 'user', 'content': '请只回复 JSON：{"ok":true}'},
      ],
      'response_format': {'type': 'json_object'},
      'temperature': 0.0,
      'max_tokens': 32,
    });
    await _postChat(payload, delays: const [], callTimeout: callTimeout);
  }

  Future<String> _postChat(
    String payload, {
    required List<Duration> delays,
    required Duration callTimeout,
  }) async {
    if (!config.hasApiKey) {
      throw const TagProviderException(
        '未配置 API Key',
        statusCode: 401,
        isAuthError: true,
        retryable: false,
      );
    }
    final Uri uri;
    try {
      uri = config.chatCompletionsUri();
      if (uri.scheme != 'http' && uri.scheme != 'https' || uri.host.isEmpty) {
        throw const FormatException('仅支持 http/https 地址');
      }
    } catch (e) {
      throw TagProviderException(
        sanitizeSecret('Base URL 格式无效：$e', config.apiKey),
        retryable: false,
      );
    }

    final headers = <String, String>{
      'Authorization': 'Bearer ${config.apiKey.trim()}',
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
    };

    for (var attempt = 0; attempt <= delays.length; attempt++) {
      try {
        final response = await _httpPost(uri, headers, payload, callTimeout);
        final status = response.statusCode;

        if (status == 200) {
          return _extractMessageContent(response.body);
        }

        final detail = _extractErrorDetail(response.body);
        if (status == 401 || status == 403) {
          throw TagProviderException(
            sanitizeSecret(
              'API Key 无效或无权限（HTTP $status）$detail',
              config.apiKey,
            ),
            statusCode: status,
            isAuthError: true,
            retryable: false,
          );
        }

        final retryable = status == 429 || status == 408 || status >= 500;
        final err = TagProviderException(
          sanitizeSecret(
            '打标接口返回 HTTP $status$detail',
            config.apiKey,
          ),
          statusCode: status,
          retryable: retryable,
        );
        if (!retryable || attempt == delays.length) throw err;
      } on TagProviderException {
        rethrow;
      } on TimeoutException {
        final err = TagProviderException(
          '请求超时（>${callTimeout.inSeconds}s）',
          retryable: true,
        );
        if (attempt == delays.length) throw err;
      } on IOException catch (e) {
        final err = TagProviderException(
          sanitizeSecret('网络请求失败：$e', config.apiKey),
          retryable: true,
        );
        if (attempt == delays.length) throw err;
      } catch (e) {
        throw TagProviderException(
          sanitizeSecret('调用打标接口异常：$e', config.apiKey),
          retryable: false,
        );
      }

      await _delay(delays[attempt]);
    }

    throw const TagProviderException('请求失败：重试次数已耗尽', retryable: true);
  }

  String _extractMessageContent(String body) {
    try {
      final root = json.decode(body);
      if (root is! Map<String, Object?>) {
        throw const FormatException('响应根节点不是 JSON 对象');
      }
      final choices = root['choices'];
      if (choices is! List || choices.isEmpty) {
        throw const FormatException('响应缺少 choices');
      }
      final first = choices.first;
      if (first is! Map<String, Object?>) {
        throw const FormatException('choices[0] 格式无效');
      }
      final message = first['message'];
      if (message is! Map<String, Object?>) {
        throw const FormatException('choices[0].message 缺失');
      }
      final content = message['content'];
      if (content is! String || content.trim().isEmpty) {
        throw const FormatException('模型返回内容为空');
      }
      return content;
    } on FormatException catch (e) {
      throw TagProviderException(
        sanitizeSecret('响应格式异常：${e.message}', config.apiKey),
        statusCode: 200,
        retryable: false,
      );
    }
  }

  String _extractErrorDetail(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return '';
    try {
      final decoded = json.decode(trimmed);
      if (decoded is Map<String, Object?>) {
        final err = decoded['error'];
        if (err is Map<String, Object?> && err['message'] is String) {
          return '：${(err['message']! as String).trim()}';
        }
        if (decoded['message'] is String) {
          return '：${(decoded['message']! as String).trim()}';
        }
      }
    } catch (_) {
      // 忽略非 JSON 错误体
    }
    final snippet = trimmed.length > 160 ? '${trimmed.substring(0, 160)}…' : trimmed;
    return '：$snippet';
  }

  static Future<HttpJsonResponse> _defaultHttpPost(
    Uri uri,
    Map<String, String> headers,
    String body,
    Duration timeout,
  ) async {
    final client = HttpClient()..connectionTimeout = timeout;
    try {
      final request = await client.postUrl(uri).timeout(timeout);
      headers.forEach(request.headers.set);
      final encoded = utf8.encode(body);
      request.contentLength = encoded.length;
      request.add(encoded);
      final response = await request.close().timeout(timeout);
      final responseBody =
          await response.transform(utf8.decoder).join().timeout(timeout);
      return HttpJsonResponse(statusCode: response.statusCode, body: responseBody);
    } finally {
      client.close(force: true);
    }
  }
}
