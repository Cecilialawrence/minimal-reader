import 'dart:math';

/// 随机挑书：**不放回**抽取。
///
/// 为什么不直接用 `Random().nextInt(n)`：那样可能连着十次抽到同一本，
/// 用户会以为按钮坏了。这里用洗牌队列，一轮内不重复，
/// 抽完整轮再重新洗牌（并避开刚抽过的那本，防止边界处连抽）。
class RandomBookPicker {
  final List<int> _queue = [];
  int? _last;

  /// 从 [ids] 中抽一本。`ids` 为空时返回 null。
  int? pick(List<int> ids, {Random? random}) {
    if (ids.isEmpty) return null;
    final rng = random ?? Random();

    // 结果集变了（筛选变化 / 书被删）：把已不在集合里的 id 从队列剔除。
    final alive = ids.toSet();
    _queue.removeWhere((id) => !alive.contains(id));

    if (_queue.isEmpty) {
      _queue
        ..addAll(ids)
        ..shuffle(rng);
      // 重新洗牌后，避免第一张就是上一轮刚抽到的那本。
      if (_queue.length > 1 && _queue.first == _last) {
        final first = _queue[0];
        _queue[0] = _queue[1];
        _queue[1] = first;
      }
    }

    final picked = _queue.removeAt(0);
    _last = picked;
    return picked;
  }

  /// 清空内部状态（例如切换筛选条件后重新开始）。
  void reset() {
    _queue.clear();
    _last = null;
  }
}