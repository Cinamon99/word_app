import 'package:flutter/material.dart';

/// 学习热力图组件
///
/// 以日历网格形式展示当月每天的学习单词数量，
/// 颜色深浅代表学习量，点击可查看当天详情
class StudyHeatmap extends StatelessWidget {

  final Map<String, int> records;

  const StudyHeatmap({
    super.key,
    required this.records,
  });

  Color getColor(int count) {

    if (count == 0) {
      return Colors.grey.shade200;
    }

    if (count <= 20) {
      return Colors.deepPurple.shade100;
    }

    if (count <= 60) {
      return Colors.deepPurple.shade300;
    }

    return Colors.deepPurple.shade600;
  }

  @override
  Widget build(BuildContext context) {

    DateTime now = DateTime.now();

    int year = now.year;
    int month = now.month;

    int daysInMonth =
        DateTime(year, month + 1, 0).day;

    int firstWeekday =
        DateTime(year, month, 1).weekday;

    List<Widget> cells = [];

    // 补空白
    for (int i = 1; i < firstWeekday; i++) {

      cells.add(
        const SizedBox(),
      );
    }

    // 日期
    for (int day = 1; day <= daysInMonth; day++) {

      String key =

          "${year.toString().padLeft(4, '0')}-"
          "${month.toString().padLeft(2, '0')}-"
          "${day.toString().padLeft(2, '0')}";

      int count = records[key] ?? 0;

      bool isToday =
          day == now.day;

      cells.add(

  GestureDetector(

    onTap: () {

      showDialog(

        context: context,

        builder: (_) {

          return AlertDialog(

            title: Text(
              '$month月$day日',
),

            content: Text(
              "学习单词：$count 个",
            ),

            actions: [

              TextButton(

                onPressed: () {

                  Navigator.pop(context);

                },

                child: const Text("确定"),
              ),
            ],
          );
        },
      );
    },

    child: Container(

      decoration: BoxDecoration(

        color: getColor(count),

        borderRadius:
            BorderRadius.circular(8),

        border: isToday
            ? Border.all(
                color: Colors.deepPurple,
                width: 2,
              )
            : null,
      ),

      child: Center(

        child: Text(

          "$day",

          style: const TextStyle(
            fontSize: 12,
          ),
        ),
      ),
    ),
  ),
);
    }

    return Column(

      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Center(

          child: Text(

            "$year年$month月",

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        const SizedBox(height: 16),

        const Row(

          mainAxisAlignment:
              MainAxisAlignment.spaceAround,

          children: [

            Text("一"),
            Text("二"),
            Text("三"),
            Text("四"),
            Text("五"),
            Text("六"),
            Text("日"),
          ],
        ),

        const SizedBox(height: 12),

        GridView.count(

          shrinkWrap: true,

          physics:
              const NeverScrollableScrollPhysics(),

          crossAxisCount: 7,

          mainAxisSpacing: 6,

          crossAxisSpacing: 6,

          childAspectRatio: 1,

          children: cells,
        ),
      ],
    );
  }
}