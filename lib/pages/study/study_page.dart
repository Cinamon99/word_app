import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../widgets/page_header.dart';
import 'study_session_page.dart';

/// 学习主页
///
/// 显示今日学习进度，并提供「学习新词」和「复习单词」两个入口。
class StudyPage extends StatelessWidget {
  const StudyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: PageHeader(title: '学习'),
            ),

            const SizedBox(height: 60),

            // 进度卡片
            _DailyProgressCard(state: state),

            const Spacer(flex: 2),

            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.school),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                    ),
                    onPressed: () {
                      final appState = context.read<AppState>();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudySessionPage(
                            mode: StudyMode.learn,
                          ),
                        ),
                      ).then((_) {
                        appState.refreshTodayStats();
                      });
                    },
                    label: const Text('学习新词'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.refresh),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                    ),
                    onPressed: () {
                      final appState = context.read<AppState>();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudySessionPage(
                            mode: StudyMode.review,
                          ),
                        ),
                      ).then((_) {
                        appState.refreshTodayStats();
                      });
                    },
                    label: const Text('复习单词'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}

/// 今日进度卡片
class _DailyProgressCard extends StatelessWidget {
  final AppState state;

  const _DailyProgressCard({required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          '今日单词：${state.todayWordCount} 个',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 10),
        Text(
          '今日组数：${state.todayGroupCount} / ${state.dailyGoal} 组',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 35),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: LinearProgressIndicator(
            value: state.todayProgress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 16),
        if (state.isTodayGoalMet)
          const Text(
            '☑️ 今日计划已完成！',
            style: TextStyle(
              fontSize: 16,
              color: Colors.deepPurple,
              fontWeight: FontWeight.bold,
            ),
          )
        else
          Text(
            '今日还需 ${state.dailyGoal - state.todayGroupCount} 组',
            style: const TextStyle(fontSize: 16),
          ),
      ],
    );
  }
}
