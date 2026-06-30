import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:word_app/services/progress_service.dart';

void main() {
  late ProgressService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    service = ProgressService(prefs);
  });

  group('当前位置', () {
    test('默认 currentIndex 为 0', () {
      expect(service.getCurrentIndex(), 0);
    });

    test('saveCurrentIndex 后 getCurrentIndex 返回正确值', () async {
      await service.saveCurrentIndex(42);
      expect(service.getCurrentIndex(), 42);
    });

    test('默认 groupIndex 为 0', () {
      expect(service.getGroupIndex(), 0);
    });

    test('saveGroupIndex 后 getGroupIndex 返回正确值', () async {
      await service.saveGroupIndex(5);
      expect(service.getGroupIndex(), 5);
    });
  });

  group('认识 / 不认识的单词', () {
    test('初始已知单词列表为空', () {
      expect(service.getKnownWords(), isEmpty);
    });

    test('addKnownWord 添加不重复单词', () async {
      await service.addKnownWord('apple');
      await service.addKnownWord('banana');
      expect(service.getKnownWords(), ['apple', 'banana']);
    });

    test('addKnownWord 不重复添加已有单词', () async {
      await service.addKnownWord('apple');
      await service.addKnownWord('apple');
      expect(service.getKnownWords(), ['apple']);
    });

    test('getKnownCount 返回正确数量', () async {
      await service.addKnownWord('apple');
      await service.addKnownWord('banana');
      expect(service.getKnownCount(), 2);
    });

    test('addUnknownWord 添加不重复单词', () async {
      await service.addUnknownWord('difficult');
      expect(service.getUnknownWords(), ['difficult']);
    });

    test('getUnknownCount 返回正确数量', () async {
      await service.addUnknownWord('a');
      await service.addUnknownWord('b');
      await service.addUnknownWord('c');
      expect(service.getUnknownCount(), 3);
    });
  });

  group('今日统计 (resetTodayIfNeeded)', () {
    test('今日单词数初始为 0', () {
      expect(service.getTodayWordCount(), 0);
    });

    test('addTodayWord 增加今日单词数', () async {
      await service.addTodayWord();
      await service.addTodayWord();
      expect(service.getTodayWordCount(), 2);
    });

    test('今日组数初始为 0', () {
      expect(service.getTodayGroupCount(), 0);
    });

    test('addTodayGroup 增加今日组数', () async {
      await service.addTodayGroup();
      expect(service.getTodayGroupCount(), 1);
    });

    test('isTodayGoalCompleted: 未达到目标时返回 false', () {
      expect(service.isTodayGoalCompleted(), false);
    });

    test('isTodayGoalCompleted: 达到目标时返回 true', () async {
      // daily goal 默认为 3
      for (int i = 0; i < 3; i++) {
        await service.addTodayGroup();
      }
      expect(service.isTodayGoalCompleted(), true);
    });

    test('getGoalProgress 返回 0~1 之间的值', () async {
      expect(service.getGoalProgress(), 0.0);
      await service.addTodayGroup();
      expect(service.getGoalProgress(), closeTo(1.0 / 3, 0.01));
    });

    test('getGoalProgress 超过 1 时截断为 1', () async {
      for (int i = 0; i < 5; i++) {
        await service.addTodayGroup();
      }
      expect(service.getGoalProgress(), 1.0);
    });
  });

  group('今日已学单词', () {
    test('初始已学单词为空', () {
      expect(service.getTodayLearnedWords(), isEmpty);
    });

    test('markWordLearnedToday 添加不重复单词', () async {
      await service.markWordLearnedToday('apple');
      await service.markWordLearnedToday('banana');
      expect(service.getTodayLearnedWords(), {'apple', 'banana'});
    });

    test('markWordLearnedToday 不重复添加', () async {
      await service.markWordLearnedToday('apple');
      await service.markWordLearnedToday('apple');
      expect(service.getTodayLearnedWords(), {'apple'});
    });

    test('hasLearnedToday 返回正确结果', () async {
      await service.markWordLearnedToday('apple');
      expect(service.hasLearnedToday('apple'), true);
      expect(service.hasLearnedToday('banana'), false);
    });
  });

  group('学习记录与连续天数', () {
    test('getStudyRecord 默认返回 0', () {
      expect(service.getStudyRecord('2026-06-30'), 0);
    });

    test('getAllStudyRecords 返回所有记录', () async {
      await service.addTodayWord();
      final records = service.getAllStudyRecords();
      expect(records, isNotEmpty);
      final today = DateTime.now().toString().substring(0, 10);
      expect(records.containsKey(today), true);
    });

    test('getCurrentStreak 至少为 0', () {
      // 如果没有记录，连续天数为 0
      final streak = service.getCurrentStreak();
      expect(streak, greaterThanOrEqualTo(0));
    });
  });

  group('每日目标与提醒', () {
    test('getDailyGoal 默认值为 3', () {
      expect(service.getDailyGoal(), 3);
    });

    test('saveDailyGoal 保存并读取', () async {
      await service.saveDailyGoal(5);
      expect(service.getDailyGoal(), 5);
    });

    test('getReminderHour 默认值为 21', () {
      expect(service.getReminderHour(), 21);
    });

    test('getReminderMinute 默认值为 0', () {
      expect(service.getReminderMinute(), 0);
    });

    test('saveReminderTime 保存并读取', () async {
      await service.saveReminderTime(8, 30);
      expect(service.getReminderHour(), 8);
      expect(service.getReminderMinute(), 30);
    });
  });

  group('本组错词', () {
    test('初始为空', () {
      expect(service.getCurrentGroupUnknownWords(), isEmpty);
    });

    test('保存并读取', () async {
      await service.saveCurrentGroupUnknownWords(['apple', 'banana']);
      expect(service.getCurrentGroupUnknownWords(), ['apple', 'banana']);
    });
  });

  group('清空', () {
    test('clearAll 清空所有数据', () async {
      await service.saveCurrentIndex(10);
      await service.addKnownWord('apple');
      await service.clearAll();
      expect(service.getCurrentIndex(), 0);
      expect(service.getKnownWords(), isEmpty);
    });
  });
}
