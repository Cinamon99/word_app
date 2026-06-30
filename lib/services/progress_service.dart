import 'package:shared_preferences/shared_preferences.dart';
import '../models/word.dart';
import 'word_service.dart';

/// 学习进度服务
///
/// 实例化时传入 SharedPreferences，避免反复异步获取。
/// 负责管理所有学习相关的数据持久化。
class ProgressService {
  final SharedPreferences _prefs;

  ProgressService(this._prefs);

  // ==================== Key 常量 ====================

  static const String currentIndexKey = 'current_index';
  static const String knownWordsKey = 'known_words';
  static const String unknownWordsKey = 'unknown_words';
  static const String todayWordCountKey = 'today_word_count';
  static const String todayGroupCountKey = 'today_group_count';
  static const String todayDateKey = 'today_date';
  static const String studyRecordPrefix = 'study_record_';
  static const String groupIndexKey = 'group_index';
  static const String currentGroupUnknownKey = 'current_group_unknown';
  static const String todayLearnedWordsKey = 'today_learned_words';
  static const String dailyGoalKey = 'daily_goal';
  static const String reminderHourKey = 'reminder_hour';
  static const String reminderMinuteKey = 'reminder_minute';

  // ==================== 当前位置 ====================

  int getCurrentIndex() => _prefs.getInt(currentIndexKey) ?? 0;
  Future<void> saveCurrentIndex(int index) async {
    await _prefs.setInt(currentIndexKey, index);
  }

  int getGroupIndex() => _prefs.getInt(groupIndexKey) ?? 0;
  Future<void> saveGroupIndex(int index) async {
    await _prefs.setInt(groupIndexKey, index);
  }

  // ==================== 单词记录 ====================

  List<String> getKnownWords() => _prefs.getStringList(knownWordsKey) ?? [];
  List<String> getUnknownWords() => _prefs.getStringList(unknownWordsKey) ?? [];
  int getKnownCount() => getKnownWords().length;
  int getUnknownCount() => getUnknownWords().length;

  Future<void> addKnownWord(String word) async {
    final words = getKnownWords();
    if (!words.contains(word)) {
      words.add(word);
      await _prefs.setStringList(knownWordsKey, words);
    }
  }

  Future<void> addUnknownWord(String word) async {
    final words = getUnknownWords();
    if (!words.contains(word)) {
      words.add(word);
      await _prefs.setStringList(unknownWordsKey, words);
    }
  }

  /// 加载已掌握的单词对象列表
  Future<List<Word>> loadKnownWords() async {
    final knownWords = getKnownWords();
    final allWords = await WordService.loadWords();
    return allWords.where((w) => knownWords.contains(w.word)).toList();
  }

  // ==================== 本组错词 ====================

  List<String> getCurrentGroupUnknownWords() =>
      _prefs.getStringList(currentGroupUnknownKey) ?? [];

  Future<void> saveCurrentGroupUnknownWords(List<String> words) async {
    await _prefs.setStringList(currentGroupUnknownKey, words);
  }

  // ==================== 今日统计（惰性重置） ====================

  /// 检查并重置今日计数（每日首次调用时触发）
  void _ensureTodayReset() {
    final today = _todayDateString();
    final saved = _prefs.getString(todayDateKey) ?? '';
    if (saved != today) {
      _prefs.setString(todayDateKey, today);
      _prefs.setInt(todayWordCountKey, 0);
      _prefs.setInt(todayGroupCountKey, 0);
      _prefs.remove(todayLearnedWordsKey);
    }
  }

  int getTodayWordCount() {
    _ensureTodayReset();
    return _prefs.getInt(todayWordCountKey) ?? 0;
  }

  int getTodayGroupCount() {
    _ensureTodayReset();
    return _prefs.getInt(todayGroupCountKey) ?? 0;
  }

  Future<void> addTodayWord() async {
    _ensureTodayReset();
    final count = (_prefs.getInt(todayWordCountKey) ?? 0) + 1;
    await _prefs.setInt(todayWordCountKey, count);
    await _saveTodayStudyRecord();
  }

  Future<void> addTodayGroup() async {
    _ensureTodayReset();
    final count = (_prefs.getInt(todayGroupCountKey) ?? 0) + 1;
    await _prefs.setInt(todayGroupCountKey, count);
  }

  Future<void> _saveTodayStudyRecord() async {
    _ensureTodayReset();
    final today = _todayDateString();
    final count = _prefs.getInt(todayWordCountKey) ?? 0;
    await _prefs.setInt('$studyRecordPrefix$today', count);
  }

  // ==================== 今日已学单词（去重） ====================

  Set<String> getTodayLearnedWords() {
    _ensureTodayReset();
    return (_prefs.getStringList(todayLearnedWordsKey) ?? []).toSet();
  }

  Future<void> markWordLearnedToday(String word) async {
    _ensureTodayReset();
    final list = _prefs.getStringList(todayLearnedWordsKey) ?? [];
    if (!list.contains(word)) {
      list.add(word);
      await _prefs.setStringList(todayLearnedWordsKey, list);
    }
  }

  bool hasLearnedToday(String word) => getTodayLearnedWords().contains(word);

  // ==================== 学习记录 & 连续天数 ====================

  /// 获取指定日期的学习记录
  int getStudyRecord(String date) =>
      _prefs.getInt('$studyRecordPrefix$date') ?? 0;

  /// 获取所有学习记录
  Map<String, int> getAllStudyRecords() {
    final records = <String, int>{};
    for (final key in _prefs.getKeys()) {
      if (key.startsWith(studyRecordPrefix)) {
        final date = key.replaceFirst(studyRecordPrefix, '');
        records[date] = _prefs.getInt(key) ?? 0;
      }
    }
    return records;
  }

  /// 计算当前连续学习天数
  int getCurrentStreak() {
    final records = getAllStudyRecords();
    int streak = 0;
    var day = DateTime.now();
    while (true) {
      final key = _dateToString(day);
      if ((records[key] ?? 0) > 0) {
        streak++;
        day = day.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  // ==================== 每日目标 & 提醒 ====================

  int getDailyGoal() => _prefs.getInt(dailyGoalKey) ?? 3;
  Future<void> saveDailyGoal(int goal) async {
    await _prefs.setInt(dailyGoalKey, goal);
  }

  int getReminderHour() => _prefs.getInt(reminderHourKey) ?? 21;
  int getReminderMinute() => _prefs.getInt(reminderMinuteKey) ?? 0;

  Future<void> saveReminderTime(int hour, int minute) async {
    await _prefs.setInt(reminderHourKey, hour);
    await _prefs.setInt(reminderMinuteKey, minute);
  }

  bool isTodayGoalCompleted() => getTodayGroupCount() >= getDailyGoal();

  double getGoalProgress() {
    final groups = getTodayGroupCount();
    final goal = getDailyGoal();
    if (goal == 0) return 0;
    return (groups / goal).clamp(0.0, 1.0);
  }

  // ==================== 清空 ====================

  Future<void> clearAll() async {
    await _prefs.clear();
  }

  // ==================== 工具方法 ====================

  static String _todayDateString() =>
      DateTime.now().toString().substring(0, 10);

  static String _dateToString(DateTime dt) =>
      dt.toString().substring(0, 10);
}
