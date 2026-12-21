import 'dart:convert';
import 'dart:typed_data';

import 'package:enough_convert/big5.dart';
import 'package:enough_convert/gbk.dart';

/// 支持的文本编码。
enum TextEncoding {
  utf8('utf-8', 'UTF-8'),
  utf8Bom('utf-8-sig', 'UTF-8 (BOM)'),
  gb18030('gb18030', 'GBK / GB18030'),
  big5('big5', 'BIG5 (繁体)'),
  utf16le('utf-16le', 'UTF-16 LE'),
  utf16be('utf-16be', 'UTF-16 BE'),
  unknown('unknown', '未知');

  const TextEncoding(this.label, this.displayName);

  final String label;
  final String displayName;

  /// 供 UI 手动切换的可选编码列表。
  static const List<TextEncoding> selectable = [
    TextEncoding.utf8,
    TextEncoding.utf8Bom,
    TextEncoding.gb18030,
    TextEncoding.big5,
    TextEncoding.utf16le,
    TextEncoding.utf16be,
  ];

  static TextEncoding fromLabel(String? label) {
    if (label == null) return TextEncoding.unknown;
    if (label == 'gbk' || label == 'gb2312') return TextEncoding.gb18030;
    for (final e in TextEncoding.values) {
      if (e.label == label) return e;
    }
    return TextEncoding.unknown;
  }
}

/// 编码检测结果。
class EncodingResult {
  const EncodingResult({
    required this.encoding,
    required this.text,
    required this.uncertain,
    required this.note,
    this.bomStripped = false,
    this.bomLength = 0,
    this.commonRatio = 0,
  });

  final TextEncoding encoding;
  final String text;

  /// true 表示检测不可靠，UI 应提供手动切换编码入口。
  final bool uncertain;

  final String note;

  /// 是否剥除了 BOM。带 BOM 的文件若按普通 UTF-8 读取，首字符会变成脏字符。
  final bool bomStripped;

  /// 已剥除的 BOM 字节长度（0 / 2 / 3），用于换算源文件真实字节偏移。
  final int bomLength;

  /// 常用汉字覆盖率，用于诊断。
  final double commonRatio;

  @override
  String toString() => '${encoding.label}'
      '${uncertain ? '(uncertain)' : ''}: $note';
}

/// 中文 TXT 编码检测。
///
/// 检测顺序**不可调换**：
/// 1. BOM 直接定音
/// 2. UTF-8 严格解码（allowMalformed=false）
/// 3. GBK/GB18030 与 BIG5 同时在 64KB 头部样本上解码打分，择优解码全文
///
/// 为什么 UTF-8 必须在 GBK/BIG5 之前：双字节编码几乎对任意字节序列都能“成功”
/// （解出一堆乱码汉字），若先试 GBK，UTF-8 文件会被误判，导致全书乱码。
class EncodingDetector {
  EncodingDetector._();

  /// 检测采样上限（64KB），避免为了探测编码而反复解码整本大书。
  static const int headLimit = 64 * 1024;

  static const GbkCodec _gbkLenient = GbkCodec(allowInvalid: true);
  static const Big5Codec _big5Lenient = Big5Codec(allowInvalid: true);

  /// 常用简体汉字。
  static const String commonHan =
      '的一是不了在人有我他这个们中来上大为和国地到以说时要就出会可也你对生能子那得于着下自之年过发后作里用道行所然家种事成方多经么去法学如都同现当没动面起看定天分还进好小部其些主样理心她本前开但因只从想实日军者意无它长把机十民第公此已工使情明性知全三又两高间由问很最重并物手应战向头文美相见被利什二等产或新己制身果加西斯月话合回特代内信表化老给世位次度门任常先海通教儿原东声提立及比员解水名真论处走义各入几口认条平系气题活尔更别打女变四神总何电数安少报才结反受目太量再感建务做接必场件计管期市直德资命山金指许统区保至队形社便空决治展马科司五基眼书非则听白却界达光放强即像难且权思王象完设式色路记南品住告类求据程北边死张该交规万取拉格望觉术领共确传师观清今切院让识候带导争运笑飞风步改收根干造言联持组每济车亲极林服快办议往元英士证近失转夫令准布始怎呢存未远叫台单影具罗字爱击流备兵连调深商算质团集百需价花党华城石级整府离况亚请技际约示复病息究线似官火断精满支视消越器容照须九增研写称企八功吗包片史委乎查轻易早曾除农找装广显吧阿李标谈吃图念六引历首医局突专费号尽另周较注语仅考落青随选列武红响虽推势参希古众构房半节土投某案黑维革划敌致陈律足态护七兴派孩验责营星够章音跟志底站严巴例防族供效续施留讲型料终答紧黄绝奇察母京段依批群项故按河米围江织害斗双境客纪采举杀攻父苏密低朝友诉止细愿千值仍男钱破网热助倒育属坐帝限船脸职速刻乐否刚威毛状率甚独球般普怕弹校苦创假久错承印晚兰试股拿脑预谁益阳若哪微尼继送急血惊伤素药适波夜省初喜卫源食险待述陆习置居劳财环排福纳欢雷警获模充负云停木游龙树疑层冷洲冲射略范竟句室异激汉村哈策演简卡罪判担州静退既衣您宗积余痛检差富灵协角占配征修皮挥胜降阶审沉坚善妈刘读啊超免压银买皇养伊怀执副乱抗犯追帮宣佛岁航优怪香著田铁控税左右份穿艺背阵草脚概恶块顿敢守酒岛托央户烈洋哥索胡款靠评版宝座释景顾弟登货互付伯慢欧换闻危忙核暗姐介坏讨丽良序升监临亮露永呼味野架域沙掉括舰鱼杂误湾吉减编楚肯测败屋跑梦散温困剑渐封救贵枪缺楼县尚毫移娘朋画班智亦耳恩短掌恐遗固席松秘谢鲁遇康虑幸均销钟诗藏赶剧票损忽巨炮旧端探湖录叶春乡附吸予礼港雨呀板庭妇归睛饭额含顺输摇招婚脱补谓督毒油疗旅泽材灭逐莫笔亡鲜词圣择寻厂睡博勒烟授诺伦岸奥唐卖俄炸载洛健堂旁宫喝借君禁阴园谋宋避抓荣姑孙逃牙束跳顶玉镇雪午练迫爷篇肉嘴馆遍凡础洞卷坦牛宁纸诸训私庄祖丝翻暴森塔默握戏隐熟骨访弱蒙歌店鬼软典欲萨伙遭盘爸扩盖弄雄稳忘亿刺拥徒姆杨齐赛趣曲刀床迎冰虚玩析窗醒妻透购替塞努休虎扬途侵刑绿兄迅套咱唉嘿喂哦嗯';

  /// 常用繁体汉字（覆盖繁简差异高频字，与 [commonHan] 合并用于 BIG5 评分）。
  static const String commonTraditionalHan =
      '這為國說時會對來們個進發後裡經麼學現當沒動開還點樣理實軍無長機電與兩高間問最重並應戰頭見產或話合給門東聲提員論處義幾認條氣爾別變總數報結體量感建務場計管資許統區隊決治展馬書聽卻界達強難權設記類據程邊張該規萬取望覺術領確傳師觀讓識帶導運飛風步改聯組濟車親極辦議往證轉準始遠叫單影羅愛擊備連調資質團集需價黨華級整離況亞請際復線斷精滿視消器照增研寫稱嗎歷史委輕易農裝廣顯標圖念歷醫局專費號盡較語僅落隨選響雖勢參眾構節敵律態興孩驗責營夠嚴防續講型終答緊黃絕察段批項圍織害鬥雙境紀舉殺蘇密訴細願值錢破網熱助屬臉職樂剛威獨球彈創假錯承蘭試腦預誰益陽繼急驚傷藥適省衛險述陸習置勞財環納歡雷警獲模負雲停遊龍樹疑層衝射略範竟異激漢策簡罪擔靜既您積餘痛檢靈協佔徵揮勝降階審堅媽劉讀超壓銀買養懷執亂幫宣歲優怪鐵控稅藝陣腳概惡塊頓守島託戶烈緊評寶釋顧登貨歐換聞忙核暗壞討麗監亮露呼滾架括艦魚雜誤灣減編測敗散溫劍漸封救貴槍缺樓縣尚毫移畫智僅掌恐遺席秘謝魯慮均銷鐘詩藏趕劇損巨炮舊探錄葉鄉附禮港歸睛飯額順輸搖招脫補謂督療澤滅筆鮮詞聖擇尋廠睡煙授諾倫賣俄炸載健宮喝陰謀避榮孫逃頂鎮練迫爺嘴館遍礎洞坦寧紙諸訓莊絲翻暴塔默戲隱熟訪蒙軟欲夥盤擴蓋弄穩億擁齊賽趣曲迎虛析窗醒妻購替塞揚侵綠訊套餵';

  static final Set<int> _simplifiedCodes = commonHan.codeUnits.toSet();
  static final Set<int> _traditionalCodes = {
    ...commonHan.codeUnits,
    ...commonTraditionalHan.codeUnits,
  };

  /// 仅做 BOM 字节长度判断。
  static int bomLengthOf(Uint8List bytes, TextEncoding encoding) {
    switch (encoding) {
      case TextEncoding.utf8Bom:
      case TextEncoding.utf8:
        return _startsWith(bytes, const [0xEF, 0xBB, 0xBF]) ? 3 : 0;
      case TextEncoding.utf16le:
        return _startsWith(bytes, const [0xFF, 0xFE]) ? 2 : 0;
      case TextEncoding.utf16be:
        return _startsWith(bytes, const [0xFE, 0xFF]) ? 2 : 0;
      case TextEncoding.gb18030:
      case TextEncoding.big5:
      case TextEncoding.unknown:
        return 0;
    }
  }

  /// 按指定编码解码一段字节切片（用于按章 seek 读取）。
  static String decodeSlice(
    Uint8List bytes,
    TextEncoding encoding, {
    bool stripBom = false,
  }) {
    if (bytes.isEmpty) return '';
    return _decodeAs(bytes, encoding.label, stripBom: stripBom)?.text ??
        utf8.decode(bytes, allowMalformed: true);
  }

  /// 检测编码并解码全文。
  ///
  /// [forceEncoding] 非空时跳过检测，直接按指定编码解码（UI 手动切换用）。
  static EncodingResult detect(Uint8List bytes, {String? forceEncoding}) {
    if (bytes.isEmpty) {
      return const EncodingResult(
        encoding: TextEncoding.utf8,
        text: '',
        uncertain: true,
        note: '空文件',
      );
    }

    if (forceEncoding != null && forceEncoding.isNotEmpty) {
      final forced = _decodeAs(bytes, forceEncoding, stripBom: true);
      if (forced != null) {
        final enc = TextEncoding.fromLabel(forceEncoding);
        return EncodingResult(
          encoding: enc,
          text: forced.text,
          uncertain: false,
          note: '用户指定编码',
          bomStripped: forced.bomLength > 0,
          bomLength: forced.bomLength,
          commonRatio: _score(
            forced.text,
            traditional: enc == TextEncoding.big5,
          ).commonRatio,
        );
      }
    }

    // 1) BOM
    if (_startsWith(bytes, const [0xEF, 0xBB, 0xBF])) {
      final body = Uint8List.sublistView(bytes, 3);
      final text = utf8.decode(body, allowMalformed: true);
      return EncodingResult(
        encoding: TextEncoding.utf8Bom,
        text: text,
        uncertain: false,
        note: 'UTF-8 BOM',
        bomStripped: true,
        bomLength: 3,
        commonRatio: _score(text).commonRatio,
      );
    }
    if (_startsWith(bytes, const [0xFF, 0xFE])) {
      final text = _decodeUtf16(Uint8List.sublistView(bytes, 2), littleEndian: true);
      return EncodingResult(
        encoding: TextEncoding.utf16le,
        text: text,
        uncertain: false,
        note: 'UTF-16 LE BOM',
        bomStripped: true,
        bomLength: 2,
        commonRatio: _score(text).commonRatio,
      );
    }
    if (_startsWith(bytes, const [0xFE, 0xFF])) {
      final text = _decodeUtf16(Uint8List.sublistView(bytes, 2), littleEndian: false);
      return EncodingResult(
        encoding: TextEncoding.utf16be,
        text: text,
        uncertain: false,
        note: 'UTF-16 BE BOM',
        bomStripped: true,
        bomLength: 2,
        commonRatio: _score(text).commonRatio,
      );
    }

    // 2) UTF-8 严格解码（仅当头部被截断时才允许回退 1~3 字节）
    final truncated = bytes.length > headLimit;
    final head = truncated ? Uint8List.sublistView(bytes, 0, headLimit) : bytes;
    if (_isValidUtf8(head, truncated: truncated)) {
      final text = utf8.decode(bytes, allowMalformed: true);
      return EncodingResult(
        encoding: TextEncoding.utf8,
        text: text,
        uncertain: false,
        note: 'UTF-8 严格解码通过',
        commonRatio: _score(text).commonRatio,
      );
    }

    // 3) GBK/GB18030 vs BIG5：先在 64KB 头部样本上打分，再解码全文一次。
    // 使用容错解码，避免整本大书因单个损坏字节而退回 UTF-8 变成全书乱码。
    final doubleByteHead = truncated ? _trimDanglingDoubleByte(head) : head;
    final gbkHeadText = _gbkLenient.decode(doubleByteHead);
    final big5HeadText = _big5Lenient.decode(doubleByteHead);
    final gbkScore = _score(gbkHeadText, traditional: false);
    final big5Score = _score(big5HeadText, traditional: true);

    final pickBig5 = big5HeadText.isNotEmpty &&
        (big5Score.rank > gbkScore.rank + 0.05 ||
            (big5Score.ok && !gbkScore.ok));

    if (pickBig5) {
      final full = truncated ? _big5Lenient.decode(bytes) : big5HeadText;
      return EncodingResult(
        encoding: TextEncoding.big5,
        text: full,
        uncertain: !big5Score.ok,
        note: big5Score.ok
            ? 'BIG5 启发式校验通过'
            : 'BIG5 解码但校验未过：${big5Score.note}',
        commonRatio: big5Score.commonRatio,
      );
    }

    if (gbkHeadText.isNotEmpty) {
      final full = truncated ? _gbkLenient.decode(bytes) : gbkHeadText;
      return EncodingResult(
        encoding: TextEncoding.gb18030,
        text: full,
        uncertain: !gbkScore.ok,
        note: gbkScore.ok
            ? 'GB18030 启发式校验通过'
            : 'GB18030 解码但校验未过：${gbkScore.note}',
        commonRatio: gbkScore.commonRatio,
      );
    }

    // 4) 兜底
    return EncodingResult(
      encoding: TextEncoding.unknown,
      text: utf8.decode(bytes, allowMalformed: true),
      uncertain: true,
      note: '无法判定编码，需手动指定',
    );
  }

  /// 裁掉截断在 64KB 边界上的半个双字节字符。
  static Uint8List _trimDanglingDoubleByte(Uint8List head) {
    var trailingHigh = 0;
    for (var i = head.length - 1; i >= 0 && head[i] >= 0x80; i--) {
      trailingHigh++;
    }
    if (trailingHigh.isOdd && head.length > 1) {
      return Uint8List.sublistView(head, 0, head.length - 1);
    }
    return head;
  }

  /// 把字符偏移换算成**源编码**下的字节偏移（不含 BOM）。
  static Map<int, int> charToByteOffsets(
    String text,
    Iterable<int> charOffsets, {
    TextEncoding encoding = TextEncoding.utf8,
  }) {
    final targets = charOffsets.toSet();
    final result = <int, int>{};
    var bytePos = 0;
    if (targets.contains(0)) result[0] = 0;
    for (var i = 0; i < text.length; i++) {
      bytePos += _byteLengthOf(text.codeUnitAt(i), encoding);
      if (targets.contains(i + 1)) result[i + 1] = bytePos;
    }
    return result;
  }

  static int _byteLengthOf(int code, TextEncoding encoding) {
    switch (encoding) {
      case TextEncoding.gb18030:
      case TextEncoding.big5:
        return code < 0x80 ? 1 : 2;
      case TextEncoding.utf16le:
      case TextEncoding.utf16be:
        return 2;
      case TextEncoding.utf8:
      case TextEncoding.utf8Bom:
      case TextEncoding.unknown:
        return _utf8Len(code);
    }
  }

  static int _utf8Len(int code) {
    if (code < 0x80) return 1;
    if (code < 0x800) return 2;
    if (code >= 0xD800 && code <= 0xDBFF) return 4;
    if (code >= 0xDC00 && code <= 0xDFFF) return 0;
    return 3;
  }

  static bool _startsWith(Uint8List bytes, List<int> prefix) {
    if (bytes.length < prefix.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[i] != prefix[i]) return false;
    }
    return true;
  }

  static bool _isValidUtf8(Uint8List data, {required bool truncated}) {
    final maxTrim = truncated ? 3 : 0;
    for (var trim = 0; trim <= maxTrim && trim < data.length; trim++) {
      final view =
          trim == 0 ? data : Uint8List.sublistView(data, 0, data.length - trim);
      try {
        utf8.decode(view, allowMalformed: false);
        return true;
      } on FormatException {
        continue;
      }
    }
    return false;
  }

  static String _decodeUtf16(Uint8List bytes, {required bool littleEndian}) {
    final units = Uint16List(bytes.length >> 1);
    for (var i = 0; i < units.length; i++) {
      final a = bytes[i * 2];
      final b = bytes[i * 2 + 1];
      units[i] = littleEndian ? (a | (b << 8)) : ((a << 8) | b);
    }
    return String.fromCharCodes(units);
  }

  static ({String text, int bomLength})? _decodeAs(
    Uint8List bytes,
    String label, {
    required bool stripBom,
  }) {
    switch (label) {
      case 'utf-8':
        final bom =
            stripBom && _startsWith(bytes, const [0xEF, 0xBB, 0xBF]) ? 3 : 0;
        final body = bom > 0 ? Uint8List.sublistView(bytes, bom) : bytes;
        return (text: utf8.decode(body, allowMalformed: true), bomLength: bom);
      case 'utf-8-sig':
        final bom =
            stripBom && _startsWith(bytes, const [0xEF, 0xBB, 0xBF]) ? 3 : 0;
        final body = bom > 0 ? Uint8List.sublistView(bytes, bom) : bytes;
        return (text: utf8.decode(body, allowMalformed: true), bomLength: bom);
      case 'utf-16le':
        final bom = stripBom && _startsWith(bytes, const [0xFF, 0xFE]) ? 2 : 0;
        final body = bom > 0 ? Uint8List.sublistView(bytes, bom) : bytes;
        return (text: _decodeUtf16(body, littleEndian: true), bomLength: bom);
      case 'utf-16be':
        final bom = stripBom && _startsWith(bytes, const [0xFE, 0xFF]) ? 2 : 0;
        final body = bom > 0 ? Uint8List.sublistView(bytes, bom) : bytes;
        return (text: _decodeUtf16(body, littleEndian: false), bomLength: bom);
      case 'gb18030':
      case 'gbk':
      case 'gb2312':
        return (text: _gbkLenient.decode(bytes), bomLength: 0);
      case 'big5':
        return (text: _big5Lenient.decode(bytes), bomLength: 0);
      default:
        return null;
    }
  }

  static _TextScore _score(String text, {bool traditional = false}) {
    if (text.isEmpty) return const _TextScore(false, '空文本', 0, -10);
    const sampleLimit = 20000;
    final sampleLen = text.length > sampleLimit ? sampleLimit : text.length;
    final dict = traditional ? _traditionalCodes : _simplifiedCodes;

    var control = 0;
    var replacement = 0;
    var cjk = 0;
    var common = 0;

    for (var i = 0; i < sampleLen; i++) {
      final code = text.codeUnitAt(i);
      if (code == 0xFFFD) {
        replacement++;
        continue;
      }
      if (code < 0x20 && code != 0x0A && code != 0x0D && code != 0x09) {
        control++;
        continue;
      }
      final isCjk = (code >= 0x4E00 && code <= 0x9FFF) ||
          (code >= 0x3400 && code <= 0x4DBF);
      if (isCjk) {
        cjk++;
        if (dict.contains(code)) {
          common++;
        }
      }
    }

    if (sampleLen == 0) return const _TextScore(false, '样本为空', 0, -10);

    final replacementRatio = replacement / sampleLen;
    final cjkRatio = cjk / sampleLen;
    final commonRatio = cjk == 0 ? 0.0 : common / cjk;
    final rank = commonRatio -
        replacementRatio * 10 -
        (control > 3 ? 0.5 : 0.0) +
        (cjkRatio * 0.1);

    if (replacementRatio > 0.005) {
      return _TextScore(
        false,
        '替换字符占比 ${(replacementRatio * 100).toStringAsFixed(1)}%',
        commonRatio,
        rank,
      );
    }
    if (control > 3) {
      return _TextScore(false, '控制字符过多($control)', commonRatio, rank);
    }
    if (cjkRatio < 0.3) {
      return _TextScore(
        false,
        '汉字占比过低 ${(cjkRatio * 100).toStringAsFixed(1)}%',
        commonRatio,
        rank,
      );
    }
    if (commonRatio < 0.30) {
      return _TextScore(
        false,
        '常用字占比过低 ${(commonRatio * 100).toStringAsFixed(1)}%',
        commonRatio,
        rank,
      );
    }
    return _TextScore(true, 'ok', commonRatio, rank);
  }
}

class _TextScore {
  const _TextScore(this.ok, this.note, this.commonRatio, this.rank);

  final bool ok;
  final String note;
  final double commonRatio;
  final double rank;
}
