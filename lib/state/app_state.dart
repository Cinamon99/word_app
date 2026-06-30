import 'package:flutter/foundation.dart';
import '../services/progress_service.dart';
import '../services/word_service.dart';

/// 应用级共享状态
///
/// 所有页面通过 Provider／context.read/watch 访问，
/// 避免手动 [setState]+[loadData] 的繁琐模式。
class AppState extends ChangeNotifier {
  final ProgressService progress;

  AppState(this.progress);

  // ==================== 公开状态 ====================

  // 今日统计
  int todayWordCount = 0;
  int todayGroupCount = 0;
  int dailyGoal = 3;

  // 词库进度
  int knownCount = 0;
  int totalWords = 0;

  // 连续天数
  int streakDays = 0;

  // 学习记录（热力图用）
  Map<String, int> records = {};

  // 提醒时间
  int reminderHour = 21;
  int reminderMinute = 0;

  // 加载状态
  bool isLoading = false;
  String? errorMessage;

  // ==================== 加载方法 ====================

  /// 刷新所有统计数据
  Future<void> loadAll() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      todayWordCount = progress.getTodayWordCount();
      todayGroupCount = progress.getTodayGroupCount();
      dailyGoal = progress.getDailyGoal();
      knownCount = progress.getKnownCount();
      streakDays = progress.getCurrentStreak();
      records = progress.getAllStudyRecords();
      reminderHour = progress.getReminderHour();
      reminderMinute = progress.getReminderMinute();

      final allWords = await WordService.loadWords();
      totalWords = allWords.length;
    } catch (e) {
      errorMessage = e.toString();
    }

    isLoading = false;
    notifyListeners();
  }

  /// 刷新今日统计（轻量，不重新加载词库）
  void refreshTodayStats() {
    todayWordCount = progress.getTodayWordCount();
    todayGroupCount = progress.getTodayGroupCount();
    knownCount = progress.getKnownCount();
    streakDays = progress.getCurrentStreak();
    notifyListeners();
  }

  // ==================== 便捷计算属性 ====================

  double get todayProgress {
    if (dailyGoal == 0) return 0;
    return (todayGroupCount / dailyGoal).clamp(0.0, 1.0);
  }

  double get overallProgress {
    if (totalWords == 0) return 0;
    return knownCount / totalWords;
  }

  int get remainingWords => totalWords - knownCount;
  int get remainingGroups => (remainingWords / 7).ceil();
  int get remainingDays =>
      dailyGoal > 0 ? (remainingGroups / dailyGoal).ceil() : 0;

  bool get isTodayGoalMet => todayGroupCount >= dailyGoal;
}
