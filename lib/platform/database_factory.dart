import 'dart:io';

import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

import '../core/data/database.dart';

/// 打开真实落盘的数据库。
///
/// 为什么放在 platform 而不是 core：它 import 了 path_provider（Flutter 插件），
/// 而 core 的硬规则是「不依赖 Flutter，测试能纯 Dart 跑」。
Future<AppDatabase> openAppDatabase() async {
  final dir = await getApplicationDocumentsDirectory();
  final path = '${dir.path}${Platform.pathSeparator}minimal_reader.sqlite';
  return AppDatabase(NativeDatabase(File(path)));
}