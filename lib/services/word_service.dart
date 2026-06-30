import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/word.dart';

/// 单词加载服务
///
/// 负责从本地资源文件中加载单词数据。
/// 首次调用后缓存结果，避免重复解析 JSON。
class WordService {
  static List<Word>? _cached;

  /// 加载所有单词列表
  ///
  /// 首次调用时从 assets JSON 读取并解析，之后返回缓存。
  static Future<List<Word>> loadWords() async {
    if (_cached != null) return _cached!;

    try {
      final jsonString =
          await rootBundle.loadString('assets/words/ielts.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      _cached = jsonList.map((item) => Word.fromJson(item)).toList();
      return _cached!;
    } catch (e) {
      throw Exception('单词数据加载失败: $e');
    }
  }

  /// 清空缓存（用于测试或刷新数据）
  static void clearCache() {
    _cached = null;
  }
}
