import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/word.dart';
import '../../services/progress_service.dart';
import '../../services/word_service.dart';
import '../../state/app_state.dart';
import '../word_detail_page.dart';
import 'group_summary_page.dart';

/// 学习模式
enum StudyMode { learn, review }

/// 学习 / 复习页面（合并版）
///
/// 采用 7 词一组的学习模式，混合新词与遗留错词。
/// 用户选择「认识」或「不认识」，不认识的词进入错词队列循环复习。
class StudySessionPage extends StatefulWidget {
  final StudyMode mode;

  const StudySessionPage({super.key, required this.mode});

  @override
  State<StudySessionPage> createState() => _StudySessionPageState();
}

class _StudySessionPageState extends State<StudySessionPage> {
  List<Word> words = [];
  List<Word> currentGroupWords = [];
  List<String> currentGroupUnknownWords = [];
  List<String> carryOverWords = [];

  int currentIndex = 0;
  int groupIndex = 0;
  bool isLoading = true;

  late final ProgressService _progress;

  @override
  void initState() {
    super.initState();
    _progress = context.read<AppState>().progress;
    loadWords();
  }

  Future<void> loadWords() async {
    if (widget.mode == StudyMode.learn) {
      words = await WordService.loadWords();
      currentIndex = _progress.getCurrentIndex();
    } else {
      words = await _progress.loadKnownWords();
      currentIndex = 0;
    }

    groupIndex = _progress.getGroupIndex();
    currentGroupUnknownWords = _progress.getCurrentGroupUnknownWords();

    if (currentIndex >= words.length) {
      currentIndex = 0;
    }

    buildCurrentGroup();
    setState(() => isLoading = false);
  }

  void buildCurrentGroup() {
    currentGroupWords.clear();

    // 本轮最多取 3 个旧词
    final oldCount = carryOverWords.length >= 3 ? 3 : carryOverWords.length;
    final oldForThisRound = carryOverWords.sublist(0, oldCount);
    final newWordCount = 7 - oldForThisRound.length;

    // 新词
    for (int i = 0; i < newWordCount; i++) {
      final idx = widget.mode == StudyMode.review
          ? (currentIndex + i) % words.length
          : currentIndex + i;
      if (idx < words.length) {
        currentGroupWords.add(words[idx]);
      }
    }

    // 旧词（遗留错词）
    for (final wordText in oldForThisRound) {
      try {
        currentGroupWords.add(
          words.firstWhere((w) => w.word == wordText),
        );
      } catch (_) {}
    }
  }

  Future<void> onKnown() async {
    if (widget.mode == StudyMode.learn) {
      final state = context.read<AppState>();
      if (!state.progress.hasLearnedToday(currentWord.word)) {
        await _progress.addTodayWord();
        await _progress.markWordLearnedToday(currentWord.word);
      }
      await _progress.addKnownWord(currentWord.word);
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WordDetailPage(
          word: currentWord,
          onNext: nextWord,
        ),
      ),
    );
  }

  Future<void> onUnknown() async {
    if (widget.mode == StudyMode.learn) {
      await _progress.addTodayWord();
    }

    currentGroupUnknownWords.add(currentWord.word);
    await _progress.saveCurrentGroupUnknownWords(currentGroupUnknownWords);

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WordDetailPage(
          word: currentWord,
          onNext: nextWord,
        ),
      ),
    );
  }

  Future<void> nextWord() async {
    if (groupIndex < currentGroupWords.length - 1) {
      setState(() => groupIndex++);
      await _progress.saveGroupIndex(groupIndex);
      return;
    }

    // 一组学完，跳转到小结页
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GroupSummaryPage(
          groupWords: currentGroupWords,
          unknownWords: currentGroupUnknownWords,
          onNextGroup: _handleNextGroup,
        ),
      ),
    );
  }

  Future<void> _handleNextGroup() async {
    final usedOldCount = carryOverWords.length >= 3 ? 3 : carryOverWords.length;

    // 删除本轮已取的旧词
    if (usedOldCount > 0) {
      carryOverWords.removeRange(0, usedOldCount);
    }

    // 本轮不会的词加入队尾
    for (final word in currentGroupUnknownWords) {
      if (!carryOverWords.contains(word)) {
        carryOverWords.add(word);
      }
    }

    // 前进
    currentIndex += (7 - usedOldCount);
    await _progress.saveCurrentIndex(currentIndex);

    groupIndex = 0;
    await _progress.saveGroupIndex(0);

    currentGroupUnknownWords.clear();
    await _progress.saveCurrentGroupUnknownWords([]);

    if (widget.mode == StudyMode.learn) {
      await _progress.addTodayGroup();
    }

    buildCurrentGroup();
    setState(() {});
  }

  Word get currentWord => currentGroupWords[groupIndex];

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // 复习模式且无单词
    if (widget.mode == StudyMode.review && words.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('复习')),
        body: const Center(
          child: Text('还没有已掌握的单词哦 📖'),
        ),
      );
    }

    final label = widget.mode == StudyMode.learn ? '学习新词' : '复习';

    return Scaffold(
      appBar: AppBar(
        title: Text('$label (${groupIndex + 1}/${currentGroupWords.length})'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              currentWord.word,
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 60),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onKnown,
                child: const Text('认识'),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onUnknown,
                child: const Text('不认识'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
