import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_reader/core/data/random_book_picker.dart';

void main() {
  test('结果集为空返回 null', () {
    expect(RandomBookPicker().pick([]), isNull);
  });

  test('只有一本时永远返回它', () {
    final picker = RandomBookPicker();
    for (var i = 0; i < 5; i++) {
      expect(picker.pick([7]), 7);
    }
  });

  test('一轮内不重复（AC-18：连续 10 次不重复）', () {
    final picker = RandomBookPicker();
    final ids = List.generate(12, (i) => i + 1);
    final seen = <int>[];
    for (var i = 0; i < ids.length; i++) {
      seen.add(picker.pick(ids, random: Random(i))!);
    }
    expect(seen.toSet().length, ids.length, reason: '一轮内每本只出一次');
  });

  test('连续两轮之间不会连抽同一本', () {
    final picker = RandomBookPicker();
    final ids = [1, 2, 3];
    var previous = picker.pick(ids, random: Random(1))!;
    for (var i = 0; i < 20; i++) {
      final next = picker.pick(ids, random: Random(i + 2))!;
      expect(next, isNot(previous), reason: '相邻两次不能相同');
      previous = next;
    }
  });

  test('结果集变化后，只在当前集合里抽', () {
    final picker = RandomBookPicker();
    final all = [1, 2, 3, 4, 5];
    picker.pick(all, random: Random(1));
    final subset = [4, 5];
    for (var i = 0; i < 10; i++) {
      expect(subset, contains(picker.pick(subset, random: Random(i))));
    }
  });
}