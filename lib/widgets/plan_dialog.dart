import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/notification_service.dart';
import '../../state/app_state.dart';

/// 学习计划设置对话框
class PlanDialog extends StatefulWidget {
  const PlanDialog({super.key});

  @override
  State<PlanDialog> createState() => _PlanDialogState();
}

class _PlanDialogState extends State<PlanDialog> {
  late TextEditingController _controller;
  late TimeOfDay _selectedTime;
  late int _originalGoal;

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    _originalGoal = state.dailyGoal;
    _controller = TextEditingController(text: state.dailyGoal.toString());
    _selectedTime = TimeOfDay(
      hour: state.reminderHour,
      minute: state.reminderMinute,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('学习计划'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('每日学习几组'),
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              Text(
                '提醒时间：'
                '${_selectedTime.hour.toString().padLeft(2, '0')}:'
                '${_selectedTime.minute.toString().padLeft(2, '0')}',
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () async {
                  final result = await showTimePicker(
                    context: context,
                    initialTime: _selectedTime,
                  );
                  if (result != null) {
                    setDialogState(() => _selectedTime = result);
                  }
                },
                child: const Text('选择时间'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () async {
                final goal = int.tryParse(_controller.text) ?? _originalGoal;
                final state = context.read<AppState>();
                final progress = state.progress;

                await progress.saveDailyGoal(goal);
                await progress.saveReminderTime(
                  _selectedTime.hour,
                  _selectedTime.minute,
                );

                await NotificationService.scheduleReminder(
                  _selectedTime.hour,
                  _selectedTime.minute,
                );

                if (context.mounted) {
                  Navigator.pop(context);
                  await state.loadAll();
                }
              },
              child: const Text('保存'),
            ),
          ],
        );
      },
    );
  }
}
