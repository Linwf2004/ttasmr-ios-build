import 'dart:async';
import 'package:flutter/foundation.dart';
import 'bili_api.dart';

/// ASMR 助眠内容聚合仓库。
///
/// 目标：把「整个 B 站跟 ASMR/助眠相关的内容」尽可能多地聚合进来。
/// 策略：
///   1. 17 个高相关关键词轮转（实测每个关键词有大量结果）
///   2. 每个关键词抓多页，bvid 全局去重
///   3. 相关性过滤：标题/作者必须命中助眠语义，剔除无关内容
///   4. 滚动加载时持续翻页，理论上可加载上千条
class ContentRepo extends ChangeNotifier {
  final BiliApi _api = BiliApi.instance;

  /// 高相关关键词池（实测覆盖充分）。
  static const List<String> keywords = [
    'ASMR', 'asmr助眠', '助眠', '睡眠', '白噪音', '雨声助眠',
    '耳语', '口腔音', '敲击音', '轻语', '哄睡', '解压助眠',
    'ASMR 触发音', '深度睡眠', '失眠', '催眠', '自然声音',
  ];

  /// 助眠语义过滤词（标题或作者命中任一即保留）。
  static const List<String> _relevance = [
    'asmr', '助眠', '睡眠', '哄睡', '催眠', '失眠', '解压',
    '白噪音', '雨声', '轻语', '耳语', '口腔', '敲击', '触发',
    '放松', '入睡', '安神', '静心', '自然声', '睡眠音乐',
  ];

  /// 明确排除的词（避免擦边/无关）。
  static const List<String> _exclude = [
    '游戏', '解说', '鬼畜', '搞笑', '新闻', '吃鸡', '王者',
  ];

  final Map<String, BiliVideo> _pool = {};
  final List<BiliVideo> _list = [];
  bool _loading = false;
  bool _hasMore = true;
  String? _error;

  int _kwIndex = 0;
  int _page = 1;

  List<BiliVideo> get list => List.unmodifiable(_list);
  bool get isLoading => _loading;
  bool get hasMore => _hasMore;
  String? get error => _error;
  int get count => _list.length;

  /// 判断相关性。
  bool _isRelevant(BiliVideo v) {
    final text = (v.title + ' ' + v.author).toLowerCase();
    if (_exclude.any((w) => text.contains(w))) return false;
    return _relevance.any((w) => text.contains(w));
  }

  /// 首屏加载：并行抓前几个关键词的第 1 页，快速填充。
  Future<void> loadInitial() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();

    // 并行抓前 6 个关键词第 1 页
    final futures = <Future>[];
    for (var i = 0; i < 6 && i < keywords.length; i++) {
      futures.add(_fetch(keywords[i], 1));
    }
    try {
      await Future.wait(futures, eagerError: false);
    } catch (e) {
      _error = '$e';
    }
    _kwIndex = 6 % keywords.length;
    _page = 1;
    _loading = false;
    _sortAndNotify();
  }

  /// 加载更多（滚动到底部调用）。
  Future<void> loadMore() async {
    if (_loading || !_hasMore) return;
    _loading = true;
    notifyListeners();

    try {
      // 每次抓 2 个关键词的当前页
      for (var k = 0; k < 2; k++) {
        await _fetch(keywords[_kwIndex], _page);
        _kwIndex = (_kwIndex + 1) % keywords.length;
        if (_kwIndex == 0) _page++;
      }
      //  safeguard：最多翻到 25 页
      if (_page > 25) _hasMore = false;
    } catch (e) {
      _error = '$e';
    }
    _loading = false;
    _sortAndNotify();
  }

  Future<void> _fetch(String kw, int page) async {
    try {
      final r = await _api.search(kw, page: page);
      var added = 0;
      for (final v in r.videos) {
        if (v.bvid.isEmpty) continue;
        if (_pool.containsKey(v.bvid)) continue;
        if (!_isRelevant(v)) continue;
        _pool[v.bvid] = v;
        added++;
      }
      debugPrint('[ContentRepo] $kw p$page +$added (total ${_pool.length})');
      // B 站限制：无新增且已翻很多页 → 认为到底
      if (added == 0 && page > 10) _hasMore = false;
    } catch (e) {
      debugPrint('[ContentRepo] $kw p$page error: $e');
    }
  }

  void _sortAndNotify() {
    _list
      ..clear()
      ..addAll(_pool.values);
    // 按发布时间倒序（新的在前）
    _list.sort((a, b) => b.pubdate.compareTo(a.pubdate));
    notifyListeners();
  }

  /// 按作者名聚合（主播页用）。
  Map<String, List<BiliVideo>> groupByAuthor() {
    final map = <String, List<BiliVideo>>{};
    for (final v in _list) {
      if (v.author.isEmpty) continue;
      map.putIfAbsent(v.author, () => []).add(v);
    }
    return map;
  }

  /// 按分类关键词筛选（分类页用）。
  List<BiliVideo> filter(String keyword) {
    final k = keyword.toLowerCase();
    return _list.where((v) => (v.title + ' ' + v.author).toLowerCase().contains(k)).toList();
  }

  /// 搜索（搜索页用）。
  List<BiliVideo> search(String keyword) {
    final k = keyword.toLowerCase();
    return _list.where((v) => (v.title + ' ' + v.author + ' ' + v.bvid).toLowerCase().contains(k)).toList();
  }
}
