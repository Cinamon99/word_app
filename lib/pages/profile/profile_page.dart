import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/page_header.dart';
import '../../widgets/plan_dialog.dart';
import '../../widgets/study_heatmap.dart';

/// 个人中心页面
///
/// 展示学习统计数据与学习计划设置。
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageHeader(title: '我的'),
            const SizedBox(height: 30),

            // 词库进度 + 今日学习（并排）
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    title: 'IELTS词库',
                    children: [
                      Text('已掌握：${state.knownCount} / ${state.totalWords}'),
                      const SizedBox(height: 10),
                      Text(
                        '完成率：${(state.overallProgress * 100).toStringAsFixed(1)}%',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    title: '今日学习',
                    children: [
                      Text('单词：${state.todayWordCount} 个'),
                      const SizedBox(height: 10),
                      Text('组数：${state.todayGroupCount} 组'),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 连续学习
            _StreakCard(days: state.streakDays),

            const SizedBox(height: 20),

            // 热力图
            _HeatmapCard(records: state.records),

            const SizedBox(height: 20),

            // 学习计划
            _StudyPlanCard(state: state),

            const SizedBox(height: 20),

            // 清空记录
            const _ClearDataButton(),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ==================== 小组件 ====================

class _StatCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _StatCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final int days;
  const _StreakCard({required this.days});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const Icon(Icons.local_fire_department,
                color: Colors.orange, size: 40),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('连续学习', style: TextStyle(fontSize: 18)),
                Text('$days 天',
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeatmapCard extends StatelessWidget {
  final Map<String, int> records;
  const _HeatmapCard({required this.records});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('学习热力图', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            StudyHeatmap(records: records),
          ],
        ),
      ),
    );
  }
}

class _StudyPlanCard extends StatelessWidget {
  final AppState state;
  const _StudyPlanCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('学习计划', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Text('每日目标：${state.dailyGoal} 组'),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: state.todayProgress),
            const SizedBox(height: 10),
            Text(
              state.isTodayGoalMet
                  ? '✅ 今日计划已完成'
                  : '今日进度：${state.todayGroupCount} / ${state.dailyGoal} 组',
            ),
            const SizedBox(height: 10),
            Text(
              '提醒时间：'
              '${state.reminderHour.toString().padLeft(2, '0')}:'
              '${state.reminderMinute.toString().padLeft(2, '0')}',
            ),
            const SizedBox(height: 10),
            Text(
              '剩余约 ${state.remainingGroups} 组'
              '（约 ${state.remainingDays} 天）',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => showDialog(
                  context: context,
                  builder: (_) => const PlanDialog(),
                ),
                child: const Text('修改计划'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClearDataButton extends StatelessWidget {
  const _ClearDataButton();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        icon: const Icon(Icons.delete),
        label: const Text('清空学习记录'),
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('确认清空'),
              content: const Text(
                '确定要删除所有学习记录吗？此操作无法恢复。',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('取消'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('确认'),
                ),
              ],
            ),
          );

          if (confirmed == true && context.mounted) {
            final appState = context.read<AppState>();
            await appState.progress.clearAll();
            await appState.loadAll();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('学习记录已清空')),
              );
            }
          }
        },
      ),
    );
  }
}
