/// 标签所处层级。四层受控 + 一层自由（自由标签存 `free_tags` 表）。
enum TagLayer {
  /// 第一级大类（10 个常规 + 成人向）
  l1,

  /// 题材细分（含成人子类）
  genre,

  /// 结构 / 流派（如升级流、系统流）
  structure,

  /// 感情线（如无感情线、单女主、后宫）
  romance;

  static TagLayer fromName(String value) {
    for (final layer in TagLayer.values) {
      if (layer.name == value) return layer;
    }
    return TagLayer.genre;
  }

  String get displayName => switch (this) {
        TagLayer.l1 => '大类',
        TagLayer.genre => '题材',
        TagLayer.structure => '流派结构',
        TagLayer.romance => '感情线',
      };
}

/// 内容分级：与题材正交的维度。
enum ContentRating { general, adult }

/// 标签来源，用于冲突合并：manual > site > llm。
enum TagSource { manual, site, llm }
