import 'package:flutter/material.dart';

/// 通用页面标题组件
///
/// 加粗大号标题，用于各页面顶部。
class PageHeader extends StatelessWidget {
  final String title;
  const PageHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
    );
  }
}
