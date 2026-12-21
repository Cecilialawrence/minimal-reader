/// 从网文 TXT 的文件名里提取书名与作者。
///
/// 真实书库的命名几乎没有规范，实测样本：
///   soushu2025.com@《斗破面具人》全本 作者：做只大灰狼[示例站].txt
///   soushu2025.com@青云志[示例站].txt
///   《柯南里的不柯学侦探》1-1514 作者：霞空.txt
///   凡人：截胡辛如音，复制万物！(1-123).txt
///   高中生！长生仙族系统什么鬼！.txt
/// 策略：宁可少删，不可删错（书名删错比作者缺失严重得多）。
class FileNameParser {
  FileNameParser._();

  /// 下载站前缀：`soushu2025.com@`、`www.xx.cc@` 这类。
  static final RegExp _sitePrefix = RegExp(r'^[a-zA-Z0-9.\-_]+\.[a-zA-Z]{2,6}@');

  /// 站点方括号标记：`[搜书吧]`、`[txt下载]`。
  static final RegExp _bracketSite = RegExp(r'\[[^\]]{1,12}\]');

  /// `作者：xxx` / `作者: xxx`
  static final RegExp _author = RegExp(r'(?:作者|著)\s*[:：]\s*([^\s\[\(（]{1,20})');

  /// 尾部进度标注：`1-1514`、`(1-123)`、`（1-259）`、`全本`、`完结`。
  static final RegExp _tailRange = RegExp(r'[\s\-—_]*[\(（]?\d{1,5}\s*[-~至]\s*\d{1,5}[\)）]?\s*$');
  static final RegExp _tailStatus = RegExp(r'[\s\-—_]*(全本|完结|完本|未删节|精校版?|加料版?)\s*$');

  /// 书名号内的内容。
  static final RegExp _bookMark = RegExp(r'《([^》]{1,60})》');

  /// 返回 (书名, 作者)。作者不存在时返回 null。
  static ({String title, String? author}) parse(String fileName) {
    var name = fileName.replaceAll(RegExp(r'[\\/]'), '/');
    final slash = name.lastIndexOf('/');
    if (slash >= 0) name = name.substring(slash + 1);
    name = name.replaceAll(RegExp(r'\.txt$', caseSensitive: false), '');
    name = name.replaceFirst(_sitePrefix, '');
    name = name.replaceAll(_bracketSite, '');

    String? author;
    final authorMatch = _author.firstMatch(name);
    if (authorMatch != null) {
      author = authorMatch.group(1)?.trim();
      name = name.replaceFirst(authorMatch.group(0)!, '');
    }

    // 书名号优先：书名号里的内容才可信
    final markMatch = _bookMark.firstMatch(name);
    if (markMatch != null) {
      name = markMatch.group(1) ?? name;
    }

    // 反复剥离尾部标注（`全本 作者：xx`、`1-1514` 可能连续出现）
    for (var i = 0; i < 3; i++) {
      final before = name;
      name = name.replaceAll(_tailRange, '').replaceAll(_tailStatus, '');
      if (name == before) break;
    }

    name = name
        .replaceAll(RegExp(r'[⊙★☆\s]+$'), '')
        .replaceAll(RegExp(r'^[\s\-—_·]+'), '')
        .trim();
    name = name.replaceAll(RegExp(r'[\s\-—_·]+$'), '').trim();
    if (name.isEmpty) name = fileName;

    return (title: name, author: author?.isEmpty ?? true ? null : author);
  }
}