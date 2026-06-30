import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/profile/profile_page.dart';
import 'pages/study/study_page.dart';
import 'pages/vocabulary/vocabulary_page.dart';
import 'services/notification_service.dart';
import 'services/progress_service.dart';
import 'state/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init();

  final prefs = await SharedPreferences.getInstance();
  final progress = ProgressService(prefs);
  final appState = AppState(progress);

  // 首次加载数据
  await appState.loadAll();

  runApp(
    WordApp(appState: appState),
  );
}

/// 单词学习应用根组件
class WordApp extends StatelessWidget {
  final AppState appState;

  const WordApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: appState,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Word App',
        theme: ThemeData(
          useMaterial3: true,
        ),
        home: const MainPage(),
      ),
    );
  }
}

/// 应用主页面
///
/// 包含底部导航栏，切换学习、词库、我的三个页面
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    StudyPage(),
    VocabularyPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.school),
            label: '学习',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book),
            label: '词库',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
