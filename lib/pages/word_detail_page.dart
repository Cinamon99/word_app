import 'package:flutter/material.dart';
import '../models/word.dart';
import '../widgets/info_section.dart';

/// 单词详情页面
///
/// 展示单词的完整信息，包括释义、词性、例句、同义词等。
class WordDetailPage extends StatelessWidget {
  final Word word;
  final VoidCallback? onNext;

  const WordDetailPage({
    super.key,
    required this.word,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(word.word),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              word.word,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              word.meaning,
              style: const TextStyle(fontSize: 22),
            ),
            if (word.partOfSpeech != null)
              InfoSection(title: '词性', content: word.partOfSpeech!),
            if (word.example != null)
              InfoSection(title: '例句', content: word.example!),
            if (word.exampleTranslation != null)
              InfoSection(title: '例句翻译', content: word.exampleTranslation!),
            if (word.synonyms != null)
              InfoSection(title: '同义词', content: word.synonyms!),
            if (word.antonyms != null)
              InfoSection(title: '反义词', content: word.antonyms!),
            if (word.derivatives != null)
              InfoSection(title: '派生词', content: word.derivatives!),
            if (word.collocations != null)
              InfoSection(title: '搭配用法', content: word.collocations!),
            if (word.clozeExample != null)
              InfoSection(title: '挖空例句', content: word.clozeExample!),
            if (onNext != null) ...[
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onNext!();
                  },
                  child: const Text('下一词'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
