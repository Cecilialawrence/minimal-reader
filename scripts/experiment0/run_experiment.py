#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
实验 0：验证 DeepSeek 给中文网文打流派标签的准确率。

零第三方依赖，只用 Python 标准库。
用法见同目录 README.md。

注意：--dry-run 用内置 mock 跑通全流程，不调用真实 API。
"""

from __future__ import annotations

import argparse
import concurrent.futures
import csv
import json
import os
import re
import sys
import time
import zipfile
from html import unescape
from pathlib import Path
from urllib import error, request

# ---------------------------------------------------------------- 常量

BASE = Path(__file__).resolve().parent
VOCAB_PATH = BASE / "vocab_v1.4.json"
PROMPT_PATH = BASE / "prompt_template.md"
OUT_DIR = BASE / "out"
DEFAULT_DIR = BASE / "samples"

API_BASE = os.environ.get("DEEPSEEK_BASE_URL", "https://api.deepseek.com").rstrip("/")
API_MODEL = os.environ.get("DEEPSEEK_MODEL", "deepseek-chat")
TIMEOUT = 30
MAX_WORKERS = 5
RETRY_BACKOFF = (1, 2, 4)

TEXT_SUFFIXES = (".txt", ".epub")

# 高频汉字字表（约 500 字），用于判断解码结果是否"像正常中文"
COMMON_HANZI = (
    "的一是不了在人有我他这个们中来上大为和国地到以说时要就出会可也你对生能而子那得于着下自"
    "之年过发后作里用道行所然家种事成方多经么去法学如都同现当没动面起看定天分还进好小部其些"
    "主样理心她本前开但因只从想实日军者意无力它与长把机十民第公此已工使情明性知全三又关点正"
    "业外将两高间由问很最重并物手应战向头文体政美相见被利什二等产或新己制身果加西斯月话合回"
    "特代内信表化老给世位次度门任常先海通教儿原东声提立及比员解水名真论处走义各入几口认条平"
    "系气题活尔更别打女变四神总何电数安少报才结反受目太量再感建务做接必场件计管期市直德资命"
    "山金指克许统区保至队形社便空决治展马科司五基眼书非则听白却界达光放强即像难且权思王象完"
    "设式色路记南品住告类求据程北边死张该交规万取拉格望觉术领共确传师观清今切院让识候带导争"
    "运笑飞风步改收根干造言联持组每济车亲极林服快办议往元英士证近失转夫令准布始怎呢存未远叫"
    "台单影具罗字爱击流备兵连调深商算质团集百需价花党华城石级整府离况亚请技际约示复病息究线"
    "似官火断精满支视消越器容照须九增研写称企八功吗包片史委乎查轻易早曾除农找装广显吧阿李标"
    "谈吃图念六引历首医局突专费号尽另周较注语仅考落青随选列武红响虽推势参希古众构房半节土投"
    "某案黑维革划敌致陈律足态护七兴派孩验责营星够章音跟志底站严巴例防族供效续施留讲型料终答"
    "紧黄绝奇察母京段依批群项故按河米围江织害斗双境客纪采举杀攻父苏密低朝友诉止细愿千值仍男"
    "钱破网热助倒育属坐帝限船脸职速刻乐否刚威毛状率甚独球般普怕弹校苦创假久错承印晚兰试股拿"
    "脑预谁益阳若哪微尼继送急血惊伤素药适波夜省初喜卫源食险待述陆习置居劳财环排福纳欢雷警获"
    "模充负云停木游龙树疑层冷洲冲射略范竟句室异激汉村哈策演简卡罪判担州静退既衣您宗积余痛检"
    "差富灵协角占配征修皮挥胜降阶审沉坚善妈刘读啊超免压银买皇养伊怀执副乱抗犯追帮宣佛岁航优"
    "怪香著田铁控税左右份穿艺背阵草脚概恶块顿敢守酒岛托央户烈洋哥索胡款靠评版宝座释景顾弟登"
    "货互付伯慢欧换闻危忙核暗姐介坏讨丽良序升监临亮露永呼味野架域沙掉括舰鱼杂误湾吉减编楚肯"
    "测败屋跑梦散温困剑渐封救贵枪缺楼县尚毫移娘朋画班智亦耳恩短掌恐遗固席松秘谢鲁遇康虑幸均"
    "销钟诗藏赶剧票损忽巨炮旧端探湖录叶春乡附吸予礼港雨呀板庭妇归睛饭额含顺输摇招婚脱补谓督"
    "毒油疗旅泽材灭逐莫笔亡鲜词圣择寻厂睡博勒烟授诺伦岸奥唐卖俄炸载洛健堂旁宫喝借君禁阴园谋"
    "宋避抓荣姑孙逃牙束跳顶玉镇雪午练迫爷篇肉嘴馆遍凡础洞卷坦牛宁纸诸训私庄祖丝翻暴森塔默握"
    "戏隐熟骨访弱蒙歌店鬼软典欲萨伙遭盘爸扩盖弄雄稳忘亿刺拥徒姆杨齐赛趣曲刀床迎冰虚玩析窗醒"
    "妻透购替塞努休虎扬途侵刑绿兄迅套贸毕唯谷轮库迹尤竞街促延亡胡郭岸"
)
COMMON_SET = set(COMMON_HANZI)


# ---------------------------------------------------------------- 词表

def load_vocab() -> dict:
    with VOCAB_PATH.open("r", encoding="utf-8") as f:
        return json.load(f)


def build_index(vocab: dict) -> dict:
    """把词表展开成便于查询的结构。"""
    l1_to_genres = {x["name"]: set(x["genres"]) for x in vocab["l1"]}
    genre_to_l1 = {}
    for l1, gs in l1_to_genres.items():
        for g in gs:
            genre_to_l1[g] = l1
    return {
        "l1_names": set(l1_to_genres.keys()),
        "genre_names": {x["name"] for x in vocab["genre"]},
        "structure_names": {x["name"] for x in vocab["structure"]},
        "romance_names": {x["name"] for x in vocab["romance"]},
        "l1_to_genres": l1_to_genres,
        "genre_to_l1": genre_to_l1,
    }


# ---------------------------------------------------------------- 编码检测

def is_cjk(ch: str) -> bool:
    return 0x4E00 <= ord(ch) <= 0x9FFF


def is_rare_cjk(ch: str) -> bool:
    o = ord(ch)
    return (0x3400 <= o <= 0x4DBF) or (0x20000 <= o <= 0x2FFFF) or (0xE000 <= o <= 0xF8FF)


def score_text(s: str) -> dict:
    """给解码结果打分，判断它是否'像正常中文'。"""
    info = {
        "length": len(s),
        "replacement_ratio": 0.0,
        "control_count": 0,
        "cjk_count": 0,
        "common_ratio": 0.0,
        "rare_ratio": 0.0,
        "basic_ratio": 0.0,
        "ok": False,
    }
    if not s:
        return info
    total = len(s)
    info["replacement_ratio"] = s.count("\ufffd") / total
    info["control_count"] = sum(1 for ch in s if ord(ch) < 32 and ch not in "\n\r\t")

    cjk = [ch for ch in s if is_cjk(ch) or is_rare_cjk(ch)]
    info["cjk_count"] = len(cjk)
    if not cjk:
        # 纯英文/数字内容不判失败
        info["ok"] = info["replacement_ratio"] < 0.005 and info["control_count"] < 5
        return info

    common = sum(1 for ch in cjk if ch in COMMON_SET)
    rare = sum(1 for ch in cjk if is_rare_cjk(ch))
    basic = sum(1 for ch in cjk if is_cjk(ch))
    info["common_ratio"] = common / len(cjk)
    info["rare_ratio"] = rare / len(cjk)
    info["basic_ratio"] = basic / len(cjk)
    # 两种"像正常文本"的证据：
    #   a) 简体高频字覆盖率高；或
    #   b) 字符几乎全落在 CJK 基本区（繁体 Big5 文本不在简体字表里，但落在基本区）
    common_ok = info["common_ratio"] > 0.50
    region_ok = info["rare_ratio"] < 0.02 and info["basic_ratio"] > 0.98
    info["ok"] = (
        info["replacement_ratio"] < 0.01
        and info["control_count"] < 5
        and info["rare_ratio"] < 0.20
        and (common_ok or region_ok)
    )
    return info


def detect_encoding(raw: bytes) -> dict:
    """
    编码检测：BOM -> UTF-8 严格解码 -> GB18030 -> BIG5 -> 兜底。

    顺序不能反：GB18030 对几乎任意双字节序列都能解码成功，
    如果先试 GB18030，UTF-8 文件会被误判成 GB18030 而全身乱码。
    """
    result = {"encoding": "", "text": "", "note": "", "score": {}, "uncertain": False}

    # 1) BOM
    if raw.startswith(b"\xef\xbb\xbf"):
        text = raw.decode("utf-8-sig", "replace")
        result.update(encoding="utf-8-sig", text=text, note="BOM: UTF-8",
                      score=score_text(text[:200000]))
        return result
    if raw.startswith(b"\xff\xfe"):
        result.update(encoding="utf-16", text=raw.decode("utf-16-le", "replace"),
                      note="BOM: UTF-16LE")
        return result
    if raw.startswith(b"\xfe\xff"):
        result.update(encoding="utf-16", text=raw.decode("utf-16-be", "replace"),
                      note="BOM: UTF-16BE")
        return result

    head = raw[:200000]

    # 2) UTF-8 严格解码（任何错误都不容忍）
    try:
        text = raw.decode("utf-8")
        sc = score_text(head.decode("utf-8", "ignore"))
        if sc["ok"] or sc["cjk_count"] == 0:
            result.update(encoding="utf-8", text=text, note="utf-8 strict ok", score=sc)
            return result
    except UnicodeDecodeError:
        pass

    # 3) GB18030 / BIG5 —— 用启发式评分选优
    best = None
    for enc in ("gb18030", "big5"):
        try:
            text = raw.decode(enc)
        except UnicodeDecodeError:
            continue
        sc = score_text(head.decode(enc, "ignore"))
        if best is None or (sc["ok"], sc["common_ratio"]) > (best[0]["ok"], best[0]["common_ratio"]):
            best = (sc, enc, text)

    if best and best[0]["ok"]:
        result.update(encoding=best[1], text=best[2], note=f"{best[1]} 启发式校验通过", score=best[0])
        return result

    # 4) 兜底：GB18030 + 替换字符，并标记不确定
    text = raw.decode("gb18030", "replace")
    sc = score_text(head.decode("gb18030", "ignore"))
    result.update(encoding="gb18030(replace)", text=text,
                  note="所有编码校验未通过，按 GB18030 兜底，需人工确认",
                  score=sc, uncertain=True)
    return result
# ---------------------------------------------------------------- 读取与解析

TAG_RE = re.compile(r"<[^>]+>")
SCRIPT_RE = re.compile(r"(?is)<(script|style)[^>]*>.*?</\1>")


def strip_html(html: str) -> str:
    """极简 HTML 转文本：去 script/style、去标签、反转义。"""
    html = SCRIPT_RE.sub(" ", html)
    html = re.sub(r"(?i)<br\s*/?>", "\n", html)
    html = re.sub(r"(?i)</(p|div|h[1-6]|li)>", "\n", html)
    text = TAG_RE.sub("", html)
    return unescape(text)


def read_epub_text(path: Path) -> str:
    """把 EPUB 当 zip 读：按文件名顺序收集 html/xhtml，剥标签拼成纯文本。"""
    chunks = []
    with zipfile.ZipFile(path) as zf:
        names = [n for n in zf.namelist()
                 if n.lower().endswith((".html", ".xhtml", ".htm"))]
        names.sort()
        for n in names:
            raw = zf.read(n)
            try:
                html = raw.decode("utf-8")
            except UnicodeDecodeError:
                html = raw.decode("gb18030", "replace")
            t = strip_html(html).strip()
            if t:
                chunks.append(t)
    return "\n\n".join(chunks)


def read_book(path: Path) -> dict:
    """读一本书，返回文本与元信息。"""
    info = {"path": str(path), "name": path.name, "format": path.suffix.lower().lstrip(".")}
    if path.suffix.lower() == ".epub":
        try:
            text = read_epub_text(path)
            info.update(encoding="epub(html)", note="EPUB 解包成功", uncertain=False)
        except Exception as exc:  # 脏 EPUB / 非法 zip
            return {**info, "text": "", "error": f"EPUB 解析失败: {exc}"}
    else:
        raw = path.read_bytes()
        det = detect_encoding(raw)
        text = det["text"]
        info.update(encoding=det["encoding"], note=det["note"],
                    uncertain=det["uncertain"], score=det["score"])
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    info["text"] = text
    info["length"] = len(text)
    info["title"] = path.stem
    return info


def scan_dir(root: Path) -> list:
    files = []
    for p in sorted(root.rglob("*")):
        if p.is_file() and p.suffix.lower() in TEXT_SUFFIXES:
            files.append(p)
    return files


# ---------------------------------------------------------------- 采样与特征统计

def make_samples(text: str, cfg: dict) -> dict:
    n = len(text)
    head_n = cfg.get("head_chars", 1500)
    mid_n = cfg.get("mid_chars", 500)
    tail_n = cfg.get("tail_chars", 500)

    if n <= head_n + mid_n + tail_n:
        third = max(1, n // 3)
        return {
            "head": text[:third],
            "mid": text[third:2 * third],
            "tail": text[2 * third:],
            "short": True,
        }

    mid_s = int(n * cfg.get("mid_ratio", 0.3))
    tail_s = int(n * cfg.get("tail_ratio", 0.7))
    return {
        "head": text[:head_n],
        "mid": text[mid_s:mid_s + mid_n],
        "tail": text[tail_s:tail_s + tail_n],
        "short": False,
    }


def count_feature_words(text: str, vocab: dict) -> dict:
    """统计结构层强特征词命中次数。"""
    scan = text[: vocab.get("sampling", {}).get("feature_scan_max_chars", 3000000)]
    counts = {}
    for tag, words in vocab.get("feature_words", {}).items():
        total = 0
        for w in words:
            total += scan.count(w)
        if total > 0:
            counts[tag] = total
    return dict(sorted(counts.items(), key=lambda kv: -kv[1]))


# ---------------------------------------------------------------- 提示词构造

def md_table(rows: list, headers: list) -> str:
    out = ["| " + " | ".join(headers) + " |",
           "| " + " | ".join("---" for _ in headers) + " |"]
    for r in rows:
        out.append("| " + " | ".join(str(c) for c in r) + " |")
    return "\n".join(out)


def build_prompt(book: dict, samples: dict, feat: dict, vocab: dict, idx: dict) -> str:
    tpl = PROMPT_PATH.read_text(encoding="utf-8")
    # 模板顶部是给开发者看的用法说明，以第一个 --- 分隔线结束；这部分不发给模型
    if "\n---\n" in tpl:
        tpl = tpl.split("\n---\n", 1)[1]
    limits = vocab["limits"]
    cfg = vocab.get("sampling", {})

    l1_rows = [(x["name"], "、".join(x["genres"])) for x in vocab["l1"]]
    genre_rows = [(x["code"], x["name"], x["criteria"]) for x in vocab["genre"]]
    struct_rows = [(x["code"], x["name"], x["criteria"]) for x in vocab["structure"]]
    roman_rows = [(x["code"], x["name"], x["criteria"]) for x in vocab["romance"]]
    group_rows = [(g["group"], " / ".join(g["members"]), g["rule"]) for g in vocab["structure_groups"]]
    roman_rule_rows = [(r["name"], r["rule"]) for r in vocab["romance_rules"]]
    cross_rows = [(c["name"], c["rule"]) for c in vocab["cross_layer_rules"]]

    if feat:
        feat_text = "\n".join(f"- {k}: {v} 次" for k, v in feat.items())
    else:
        feat_text = "- （无命中，可能是采样过短或文本不含典型特征词）"

    repl = {
        "{{LIMIT_L1}}": str(limits["l1"]),
        "{{LIMIT_GENRE}}": str(limits["genre"]),
        "{{LIMIT_STRUCTURE}}": str(limits["structure"]),
        "{{LIMIT_ROMANCE}}": str(limits["romance"]),
        "{{LIMIT_FREE}}": str(limits["free_tags"]),
        "{{L1_COUNT}}": str(len(vocab["l1"])),
        "{{VOCAB_VERSION}}": vocab["version"],
        "{{L1_TABLE}}": md_table(l1_rows, ["L1 大类", "下辖题材"]),
        "{{GENRE_TABLE}}": md_table(genre_rows, ["编号", "标签", "判据"]),
        "{{STRUCTURE_TABLE}}": md_table(struct_rows, ["编号", "标签", "判据"]),
        "{{ROMANCE_TABLE}}": md_table(roman_rows, ["编号", "标签", "判据"]),
        "{{STRUCTURE_GROUPS}}": md_table(group_rows, ["组", "成员", "规则"]),
        "{{ROMANCE_RULES}}": md_table(roman_rule_rows, ["标签", "规则"]),
        "{{CROSS_LAYER_RULES}}": md_table(cross_rows, ["规则", "说明"]),
        "{{FEATURE_STATS}}": feat_text,
        "{{BOOK_TITLE}}": book.get("title", book["name"]),
        "{{BOOK_AUTHOR}}": book.get("author") or "（未知）",
        "{{TEXT_LENGTH}}": str(book.get("length", 0)),
        "{{HEAD_LEN}}": str(len(samples["head"])),
        "{{MID_LEN}}": str(len(samples["mid"])),
        "{{TAIL_LEN}}": str(len(samples["tail"])),
        "{{MID_RATIO}}": f"{int(cfg.get('mid_ratio', 0.3) * 100)}%",
        "{{TAIL_RATIO}}": f"{int(cfg.get('tail_ratio', 0.7) * 100)}%",
        "{{SAMPLE_HEAD}}": samples["head"] or "（无）",
        "{{SAMPLE_MID}}": samples["mid"] or "（无）",
        "{{SAMPLE_TAIL}}": samples["tail"] or "（无）",
    }
    for k, v in repl.items():
        tpl = tpl.replace(k, v)
    return tpl


# ---------------------------------------------------------------- 结果校验

def validate_result(obj: dict, idx: dict, vocab: dict) -> tuple:
    """按 v1.2 契约校验模型输出，词表外标签一律丢弃。"""
    issues = []
    limits = vocab["limits"]

    # 编号 -> 名称映射：模型有时会直接输出 AG05/S01 这类编号
    code_map = {}
    for _k in ("genre", "structure", "romance"):
        for _x in vocab.get(_k, []):
            if _x.get("code"):
                code_map[_x["code"].upper()] = _x["name"]

    def pick_list(key, allowed, limit):
        vals = obj.get(key) or []
        if not isinstance(vals, list):
            issues.append(f"{key} 不是数组，已重置")
            vals = []
        clean, dropped = [], []
        for v in vals:
            v = str(v).strip()
            if v.upper() in code_map:
                v = code_map[v.upper()]
            if v in allowed and v not in clean:
                clean.append(v)
            elif v:
                dropped.append(v)
        if dropped:
            issues.append(f"{key} 丢弃词表外标签: {dropped}")
        if len(clean) > limit:
            issues.append(f"{key} 超出上限 {limit}，已截断")
            clean = clean[:limit]
        return clean

    l1 = pick_list("l1", idx["l1_names"], limits["l1"])
    genre = pick_list("genre", idx["genre_names"], limits["genre"])
    structure = pick_list("structure", idx["structure_names"], limits["structure"])
    romance = pick_list("romance", idx["romance_names"], limits["romance"])
    free_tags = obj.get("free_tags") or []
    if not isinstance(free_tags, list):
        free_tags = []
    free_tags = [str(x).strip() for x in free_tags if str(x).strip()][: limits["free_tags"]]

    # 契约：genre 必须属于已选 l1
    if l1 and genre:
        allowed_from_l1 = set()
        for name in l1:
            allowed_from_l1 |= idx["l1_to_genres"].get(name, set())
        bad = [g for g in genre if g not in allowed_from_l1]
        if bad:
            issues.append(f"genre 与 l1 不一致（不属于已选大类）: {bad}")
    elif not l1 and genre:
        issues.append("genre 非空但 l1 为空")

    try:
        conf = float(obj.get("confidence", 0.0))
    except (TypeError, ValueError):
        conf = 0.0
        issues.append("confidence 非数值")
    conf = max(0.0, min(1.0, conf))

    reason = str(obj.get("reason") or "").strip()
    if not reason:
        issues.append("reason 为空")

    clean = {
        "l1": l1,
        "genre": genre,
        "structure": structure,
        "romance": romance,
        "free_tags": free_tags,
        "confidence": round(conf, 3),
        "reason": reason,
        "vocabVersion": vocab["version"],
    }
    return clean, issues


# ---------------------------------------------------------------- 本地 mock（仅 --dry-run）

MOCK_IP_WORDS = ["火影", "型月", "死神", "海贼", "柯南", "咒术", "洪荒", "封神", "明日方舟", "星穹铁道"]


def mock_tag(book: dict, samples: dict, feat: dict, vocab: dict, idx: dict) -> dict:
    """
    用朴素规则产出打标结果，仅用于 --dry-run 验证流程。
    它不代表真实效果，不能用于任何准确率结论。
    """
    text = samples["head"] + samples["mid"] + samples["tail"]
    title = book.get("title", "")

    # 题材：按关键词命中数
    scores = {}
    for name, kws in vocab.get("genre_keywords", {}).items():
        hit = sum(text.count(k) for k in kws) + sum(title.count(k) for k in kws) * 3
        if hit > 0:
            scores[name] = hit
    genre = [k for k, _ in sorted(scores.items(), key=lambda kv: -kv[1])[:2]]
    if not genre:
        genre = ["都市"]

    l1 = []
    for g in genre:
        layer = idx["genre_to_l1"].get(g)
        if layer and layer not in l1:
            l1.append(layer)

    # 结构：特征词命中
    structure = list(feat.keys())[:2]

    # 感情线：极简判断
    romance = ["无感情线"]
    if "女主" in text or "女友" in text or "恋爱" in text:
        romance = ["单女主"]

    free_tags = [w for w in MOCK_IP_WORDS if w in text][:3]

    hit_total = sum(scores.values()) + sum(feat.values())
    conf = round(min(0.95, 0.45 + 0.02 * hit_total), 3)

    reason = f"mock：题材命中 {scores}；结构特征 {feat}"

    return {
        "l1": l1,
        "genre": genre,
        "structure": structure,
        "romance": romance,
        "free_tags": free_tags,
        "confidence": conf,
        "reason": reason,
        "vocabVersion": vocab["version"],
    }
# ---------------------------------------------------------------- 打标（单本）

def parse_json_content(content: str) -> dict:
    """模型可能用 ```json 包裹，这里做个容错。"""
    s = (content or "").strip()
    if s.startswith("```"):
        s = re.sub(r"^```[a-zA-Z]*\s*", "", s)
        s = re.sub(r"\s*```$", "", s)
    return json.loads(s)


def call_api(prompt: str) -> dict:
    key = os.environ.get("DEEPSEEK_API_KEY", "").strip()
    if not key:
        raise RuntimeError("未设置 DEEPSEEK_API_KEY（本次请改用 --dry-run）")

    payload = {
        "model": API_MODEL,
        "messages": [
            {"role": "system", "content": "你是严谨的中文网文流派标注员，只输出纯 JSON，不输出任何解释。"},
            {"role": "user", "content": prompt},
        ],
        "response_format": {"type": "json_object"},
        "temperature": 0.2,
        "max_tokens": 800,
    }
    data = json.dumps(payload, ensure_ascii=False).encode("utf-8")
    req = request.Request(
        f"{API_BASE}/chat/completions",
        data=data,
        method="POST",
        headers={"Content-Type": "application/json", "Authorization": f"Bearer {key}"},
    )

    last_exc = None
    for delay in (0,) + RETRY_BACKOFF:  # 0s / 1s / 2s / 4s
        if delay:
            time.sleep(delay)
        try:
            with request.urlopen(req, timeout=TIMEOUT) as resp:
                body = json.loads(resp.read().decode("utf-8"))
            return parse_json_content(body["choices"][0]["message"]["content"])
        except Exception as exc:  # 网络/限流/解析错误统一重试
            last_exc = exc
    raise RuntimeError(f"API 调用失败（已重试 {len(RETRY_BACKOFF)} 次）: {last_exc}")


def tag_book(path: Path, dry_run: bool, vocab: dict, idx: dict) -> dict:
    book = read_book(path)
    if book.get("error"):
        return {"file": book["name"], "path": book["path"], "error": book["error"]}

    samples = make_samples(book["text"], vocab.get("sampling", {}))
    feat = count_feature_words(book["text"], vocab)

    record = {
        "file": book["name"],
        "path": book["path"],
        "title": book.get("title", ""),
        "format": book["format"],
        "encoding": book.get("encoding", ""),
        "encoding_uncertain": book.get("uncertain", False),
        "encoding_note": book.get("note", ""),
        "length": book.get("length", 0),
        "feature_words": feat,
        "sample_short": samples["short"],
        "mock": dry_run,
    }

    try:
        raw = mock_tag(book, samples, feat, vocab, idx) if dry_run else call_api(
            build_prompt(book, samples, feat, vocab, idx)
        )
    except Exception as exc:
        record["error"] = str(exc)
        return record

    clean, issues = validate_result(raw, idx, vocab)
    record["result"] = clean
    record["issues"] = issues
    record["raw"] = raw
    return record


# ---------------------------------------------------------------- 子命令：打标

def cmd_tag(args, vocab: dict, idx: dict) -> int:
    root = Path(args.dir)
    if not root.exists():
        print(f"[错误] 目录不存在: {root}")
        return 2

    files = scan_dir(root)
    if args.limit:
        files = files[: args.limit]
    if not files:
        print(f"[错误] 目录下没有 .txt/.epub: {root}")
        return 2

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_DIR / "raw_results.jsonl"

    print(f"共 {len(files)} 个文件；模式：{'dry-run（mock，不调用 API）' if args.dry_run else '真实 API'}")
    records = []

    def worker(p):
        r = tag_book(p, args.dry_run, vocab, idx)
        ok = "error" not in r
        print(f"  [{'OK' if ok else 'FAIL'}] {p.name} "
              f"{'' if not ok else '| ' + r['encoding'] + ' | ' + (r['result']['genre'] or ['?'])[0]}")
        return r

    with concurrent.futures.ThreadPoolExecutor(max_workers=MAX_WORKERS) as pool:
        for r in pool.map(worker, files):
            records.append(r)

    with out_path.open("w", encoding="utf-8") as f:
        for r in records:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    ok_recs = [r for r in records if "error" not in r]
    err_recs = [r for r in records if "error" in r]
    print("\n===== 摘要 =====")
    print(f"成功 {len(ok_recs)} / 失败 {len(err_recs)}")
    if ok_recs:
        avg = sum(r["result"]["confidence"] for r in ok_recs) / len(ok_recs)
        low = sum(1 for r in ok_recs if r["result"]["confidence"] < 0.6)
        unc = sum(1 for r in ok_recs if r.get("encoding_uncertain"))
        print(f"平均置信度: {avg:.3f}；低置信度(<0.6): {low}；编码不确定: {unc}")
        enc_dist = {}
        for r in ok_recs:
            enc_dist[r["encoding"]] = enc_dist.get(r["encoding"], 0) + 1
        print(f"编码分布: {enc_dist}")
    if err_recs:
        for r in err_recs:
            print(f"  失败: {r['file']} -> {r['error']}")
    print(f"\n结果已写入: {out_path}")
    if args.dry_run:
        print("[注意] 本次是 dry-run（mock 数据），只能验证流程，不能用于任何准确率结论。")
    return 0


# ---------------------------------------------------------------- 子命令：编码检测

def cmd_encoding_detect(args) -> int:
    root = Path(args.dir)
    files = scan_dir(root)
    if not files:
        print(f"[错误] 目录下没有 .txt/.epub: {root}")
        return 2
    print(f"编码检测：{len(files)} 个文件\n")
    print(f"{'文件':<36} {'编码':<18} {'判定':<6} 说明")
    print("-" * 96)
    for p in files:
        if p.suffix.lower() == ".epub":
            print(f"{p.name:<36} {'epub':<18} {'-':<6} zip 容器，内部 html 另判")
            continue
        det = detect_encoding(p.read_bytes())
        sc = det["score"]
        flag = "不确定" if det["uncertain"] else "通过"
        extra = f"常用字占比={sc.get('common_ratio', 0):.2f} 生僻比={sc.get('rare_ratio', 0):.2f}"
        print(f"{p.name:<36} {det['encoding']:<18} {flag:<6} {det['note']} | {extra}")
    return 0


# ---------------------------------------------------------------- 子命令：生成人工标注模板

LABEL_COLUMNS = [
    "file", "title", "preview",
    "human_l1", "human_genre_1", "human_genre_2", "human_genre_3",
    "human_structure_1", "human_structure_2", "human_romance", "notes",
]


def cmd_label_out(args, vocab: dict) -> int:
    root = Path(args.dir)
    files = scan_dir(root)
    if not files:
        print(f"[错误] 目录下没有 .txt/.epub: {root}")
        return 2

    target = Path(args.label_out)
    target.parent.mkdir(parents=True, exist_ok=True)

    rows = []
    for p in files:
        book = read_book(p)
        text = book.get("text", "")
        preview = re.sub(r"\s+", " ", text[:200]).strip()
        rows.append({
            "file": p.name,
            "title": book.get("title", p.stem),
            "preview": preview,
            **{c: "" for c in LABEL_COLUMNS if c not in ("file", "title", "preview")},
        })

    # utf-8-sig：Excel 打开不乱码
    with target.open("w", encoding="utf-8-sig", newline="") as f:
        w = csv.DictWriter(f, fieldnames=LABEL_COLUMNS)
        w.writeheader()
        w.writerows(rows)

    print(f"已生成人工标注模板：{target}（{len(rows)} 行）")
    print("\n填写要求：")
    print("  1. human_l1：L1 大类，可空（留空将用 human_genre_1 反查）")
    print("  2. human_genre_1/2/3：题材层 top-3，多个用 / 分隔")
    print("  3. human_structure_1/2：结构层 top-2，不需要可留空")
    print("  4. human_romance：感情线，不需要可留空")
    print("  5. 【纪律】标注时不要先看 out/raw_results.jsonl，避免锚定；")
    print("           建议先全部标完，再看模型输出。")
    return 0
# ---------------------------------------------------------------- 子命令：报告

def split_tags(s: str) -> list:
    return [x.strip() for x in re.split(r"[、,，/|;；\s]+", s or "") if x.strip()]


def load_jsonl(path: Path) -> list:
    if not path.exists():
        return []
    out = []
    with path.open("r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                out.append(json.loads(line))
    return out


def load_human_csv(path: Path) -> list:
    with path.open("r", encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def compute_metrics(records: list, human: list, idx: dict) -> dict:
    human_by_file = {r.get("file", "").strip(): r for r in human if r.get("file", "").strip()}
    usable = [r for r in records if "error" not in r and "result" in r]

    st = {
        "total": len(records),
        "usable": len(usable),
        "errored": len(records) - len(usable),
        "matched": 0,
        "genre_top1": 0, "genre_top3": 0,
        "struct_top1": 0, "struct_top3": 0,
        "l1_hit": 0,
        "romance_hit": 0,
        "n_genre": 0, "n_struct": 0, "n_l1": 0, "n_romance": 0,
        "conf_dist": {"<0.5": 0, "0.5-0.6": 0, "0.6-0.7": 0, "0.7-0.8": 0, "0.8-0.9": 0, "0.9-1.0": 0},
        "low_conf": 0,
        "zongman_denom": 0, "zongman_cooccur": 0,
        "errors": [],
        "is_mock": any(r.get("mock") for r in usable),
    }

    for r in usable:
        res = r["result"]
        conf = res["confidence"]
        if conf < 0.5:
            st["conf_dist"]["<0.5"] += 1
        elif conf < 0.6:
            st["conf_dist"]["0.5-0.6"] += 1
        elif conf < 0.7:
            st["conf_dist"]["0.6-0.7"] += 1
        elif conf < 0.8:
            st["conf_dist"]["0.7-0.8"] += 1
        elif conf < 0.9:
            st["conf_dist"]["0.8-0.9"] += 1
        else:
            st["conf_dist"]["0.9-1.0"] += 1
        if conf < 0.6:
            st["low_conf"] += 1

        # 综漫共现：模型判为综漫的书里，有多少同时打了综漫流
        if "综漫" in (res.get("genre") or []):
            st["zongman_denom"] += 1
            if "综漫流" in (res.get("structure") or []):
                st["zongman_cooccur"] += 1

        h = human_by_file.get(r["file"])
        if not h:
            continue
        st["matched"] += 1

        hg = [x for x in [h.get("human_genre_1"), h.get("human_genre_2"), h.get("human_genre_3")] if x and x.strip()]
        hg = split_tags("/".join(hg))
        if hg:
            st["n_genre"] += 1
            if res.get("genre") and res["genre"][0] == hg[0]:
                st["genre_top1"] += 1
            if set(res.get("genre") or []) & set(hg[:3]):
                st["genre_top3"] += 1
            else:
                st["errors"].append({
                    "file": r["file"],
                    "model_genre": res.get("genre"),
                    "human_genre": hg,
                    "model_struct": res.get("structure"),
                    "reason": res.get("reason"),
                    "conf": conf,
                })

        hs = split_tags("/".join([x for x in [h.get("human_structure_1"), h.get("human_structure_2")] if x]))
        if hs:
            st["n_struct"] += 1
            if res.get("structure") and res["structure"][0] == hs[0]:
                st["struct_top1"] += 1
            if set(res.get("structure") or []) & set(hs[:3]):
                st["struct_top3"] += 1

        hl1 = split_tags(h.get("human_l1", ""))
        if not hl1 and hg:
            layer = idx["genre_to_l1"].get(hg[0])
            hl1 = [layer] if layer else []
        if hl1:
            st["n_l1"] += 1
            if set(res.get("l1") or []) & set(hl1):
                st["l1_hit"] += 1

        hr = split_tags(h.get("human_romance", ""))
        if hr:
            st["n_romance"] += 1
            if set(res.get("romance") or []) & set(hr):
                st["romance_hit"] += 1

    return st


def pct(a: int, b: int) -> str:
    return f"{a / b * 100:.1f}%" if b else "n/a"


def build_report(st: dict, records: list, human: list) -> str:
    L = []
    L.append("# 实验 0 · 打标准确率报告\n")
    L.append(f"- 生成时间：{time.strftime('%Y-%m-%d %H:%M:%S')}")
    L.append(f"- 样本总量：{st['total']}，可评测：{st['usable']}，失败：{st['errored']}")
    L.append(f"- 已与人工标注匹配：{st['matched']}\n")

    if st["is_mock"]:
        L.append("> ⚠️ **本报告的数据包含 dry-run（mock）结果，只能验证脚本流程，不能用于任何准确率结论。**\n")
    if st["matched"] == 0:
        L.append("> ⚠️ **没有任何记录匹配上人工标注 CSV，所有准确率指标为 n/a。**"
                 "请检查 CSV 的 `file` 列是否与文件名完全一致。\n")

    L.append("## 1. 总体指标\n")
    L.append("| 指标 | 命中/样本 | 命中率 | 验收线 |")
    L.append("|---|---|---|---|")
    L.append(f"| L1 大类命中率 | {st['l1_hit']}/{st['n_l1']} | {pct(st['l1_hit'], st['n_l1'])} | — |")
    L.append(f"| 题材 top-1 命中率 | {st['genre_top1']}/{st['n_genre']} | {pct(st['genre_top1'], st['n_genre'])} | — |")
    L.append(f"| **题材 top-3 命中率** | {st['genre_top3']}/{st['n_genre']} | {pct(st['genre_top3'], st['n_genre'])} | **≥ 85%** |")
    L.append(f"| 结构 top-1 命中率 | {st['struct_top1']}/{st['n_struct']} | {pct(st['struct_top1'], st['n_struct'])} | — |")
    L.append(f"| **结构 top-3 命中率** | {st['struct_top3']}/{st['n_struct']} | {pct(st['struct_top3'], st['n_struct'])} | — |")
    L.append(f"| 感情线命中率 | {st['romance_hit']}/{st['n_romance']} | {pct(st['romance_hit'], st['n_romance'])} | — |")
    L.append("")

    L.append("## 2. 置信度分布（H4）\n")
    L.append("| 区间 | 数量 |")
    L.append("|---|---|")
    for k, v in st["conf_dist"].items():
        L.append(f"| {k} | {v} |")
    L.append("")
    L.append(f"- 低置信度（< 0.6）占比：{pct(st['low_conf'], st['usable'])}（H4 验收线：≤ 20%）\n")

    L.append("## 3. 错例清单（题材 top-3 未命中）\n")
    if not st["errors"]:
        L.append("无（或无人标注可对照）。\n")
    else:
        L.append("| 文件 | 模型题材 | 人工题材 | 模型结构 | 置信度 | 模型理由 |")
        L.append("|---|---|---|---|---|---|")
        for e in st["errors"]:
            L.append("| {} | {} | {} | {} | {} | {} |".format(
                e["file"], "/".join(e["model_genre"] or []) or "（空）",
                "/".join(e["human_genre"]), "/".join(e["model_struct"] or []) or "（空）",
                e["conf"], (e["reason"] or "")[:60]))
        L.append("")

    L.append("## 4. 「综漫」与「综漫流」共现率\n")
    if st["zongman_denom"] == 0:
        L.append("样本中模型没有把任何一本判为题材「综漫」，无法判断共现率。"
                 "若你的书库里确实有综漫书，说明这批样本不具代表性。\n")
    else:
        rate = st["zongman_cooccur"] / st["zongman_denom"]
        L.append(f"- 判为题材「综漫」的书：{st['zongman_denom']} 本")
        L.append(f"- 其中同时打上结构「综漫流」：{st['zongman_cooccur']} 本")
        L.append(f"- **共现率：{rate * 100:.1f}%**\n")
        if rate > 0.85:
            L.append("> 结论：共现率 > 85%，两者的筛选区分已被抹平。**建议合并**，保留题材层「综漫」，"
                     "把「综漫流」标记为 deprecated。\n")
        elif rate >= 0.60:
            L.append("> 结论：共现率 60%~85%，处于观察区。建议扩大样本到 50 本再判定。\n")
        else:
            L.append("> 结论：共现率 < 60%，两个标签有独立价值，保留。\n")

    L.append("## 5. 决策建议（对应 docs/03、docs/05 的决策门）\n")
    g3 = st["genre_top3"] / st["n_genre"] if st["n_genre"] else 0
    s3 = st["struct_top3"] / st["n_struct"] if st["n_struct"] else 0
    tips = []
    if st["n_genre"] == 0:
        tips.append("- 无人标注数据，先完成标注再判定。")
    elif g3 >= 0.85:
        tips.append("- 题材 top-3 ≥ 85%，**H1b 通过**，可进入 v0.1 开发。")
    elif g3 >= 0.80:
        tips.append("- 题材 top-3 在 80%~85% 边缘区：改提示词或采样策略后重测一轮。")
    else:
        tips.append("- 题材 top-3 < 80%，**不通过**：先排查采样是否被广告/楔子噪声污染，再改提示词重测（最多 2 轮）。")
    if st["n_struct"] and st["n_genre"] and (g3 - s3) > 0.15:
        tips.append("- 结构层比题材层低 15 个百分点以上：**建议砍掉结构标签**，只留题材层。")
    if st["usable"] and (st["low_conf"] / st["usable"]) > 0.20:
        tips.append("- 低置信度占比 > 20%（H4 不达标）：手动确认成本过高，需补全词表或改进提示词。")
    for t in tips:
        L.append(t)
    L.append("")

    L.append("## 6. 逐本明细\n")
    L.append("| 文件 | 编码 | 字数 | l1 | 题材 | 结构 | 感情线 | 置信度 |")
    L.append("|---|---|---|---|---|---|---|---|")
    for r in records:
        if "result" not in r:
            L.append(f"| {r.get('file','')} | - | - | 失败 | {r.get('error','')[:40]} | | | |")
            continue
        res = r["result"]
        L.append("| {} | {} | {} | {} | {} | {} | {} | {} |".format(
            r["file"], r.get("encoding", ""), r.get("length", 0),
            "/".join(res.get("l1") or []) or "-",
            "/".join(res.get("genre") or []) or "-",
            "/".join(res.get("structure") or []) or "-",
            "/".join(res.get("romance") or []) or "-",
            res.get("confidence"),
        ))
    L.append("")
    return "\n".join(L)


def cmd_report(args, idx: dict) -> int:
    raw_path = OUT_DIR / "raw_results.jsonl"
    records = load_jsonl(raw_path)
    if not records:
        print(f"[错误] 找不到打标结果：{raw_path}。请先运行一次打标（可加 --dry-run）。")
        return 2

    human_path = Path(args.report)
    if not human_path.exists():
        print(f"[错误] 人工标注文件不存在：{human_path}")
        return 2
    human = load_human_csv(human_path)

    st = compute_metrics(records, human, idx)
    report = build_report(st, records, human)

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_DIR / "report.md"
    out_path.write_text(report, encoding="utf-8")

    print("===== 实验 0 摘要 =====")
    print(f"可评测 {st['usable']}（失败 {st['errored']}），匹配到人工标注 {st['matched']}")
    print(f"题材 top-3 命中率: {pct(st['genre_top3'], st['n_genre'])}  (验收线 ≥85%)")
    print(f"结构 top-3 命中率: {pct(st['struct_top3'], st['n_struct'])}")
    print(f"L1 大类命中率: {pct(st['l1_hit'], st['n_l1'])}")
    if st["zongman_denom"]:
        print(f"综漫/综漫流共现率: {st['zongman_cooccur'] / st['zongman_denom'] * 100:.1f}%")
    if st["is_mock"]:
        print("[注意] 数据包含 dry-run（mock），不能用于结论。")
    print(f"\n报告已写入: {out_path}")
    return 0


# ---------------------------------------------------------------- main

def main(argv=None) -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")

    ap = argparse.ArgumentParser(
        description="实验 0：DeepSeek 中文网文流派打标准确率验证（零第三方依赖）")
    ap.add_argument("--dir", default=str(DEFAULT_DIR), help="书籍目录（.txt/.epub，递归）")
    ap.add_argument("--encoding-detect", action="store_true", help="只做编码检测")
    ap.add_argument("--dry-run", action="store_true", help="不调用真实 API，用内置 mock 跑通流程")
    ap.add_argument("--label-out", metavar="CSV", help="生成人工标注模板到指定 CSV")
    ap.add_argument("--report", metavar="CSV", help="与人工标注 CSV 对比，生成报告")
    ap.add_argument("--limit", type=int, default=0, help="只处理前 N 个文件（调试用）")
    args = ap.parse_args(argv)

    vocab = load_vocab()
    idx = build_index(vocab)

    if args.encoding_detect:
        return cmd_encoding_detect(args)
    if args.label_out:
        return cmd_label_out(args, vocab)
    if args.report:
        return cmd_report(args, idx)
    return cmd_tag(args, vocab, idx)


if __name__ == "__main__":
    sys.exit(main())