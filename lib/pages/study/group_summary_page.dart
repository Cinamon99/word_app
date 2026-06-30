import 'package:flutter/material.dart';

import '../../models/word.dart';
import '../word_detail_page.dart';

/// 本组小结页面
///
/// 展示当前这一组所有单词的学习结果，
/// 不认识的单词会高亮显示，点击可查看详情
class GroupSummaryPage extends StatelessWidget {

  final List<Word> groupWords;

  final List<String> unknownWords;

  final VoidCallback onNextGroup;

  const GroupSummaryPage({
    super.key,
    required this.groupWords,
    required this.unknownWords,
    required this.onNextGroup,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("本组小结"),
      ),

      body: Column(

        children: [

          Expanded(

            child: ListView.builder(

              itemCount: groupWords.length,

              itemBuilder: (context, index) {

                final word = groupWords[index];

                final isUnknown =
                    unknownWords.contains(word.word);

                return ListTile(

                  title: Text(
                    word.word,

                    style: TextStyle(
                      color: isUnknown
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),

                  subtitle: Text(word.meaning),

                  onTap: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WordDetailPage(
                          word: word,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: SizedBox(
              width: double.infinity,

              child: FilledButton(

                onPressed: () {

                  onNextGroup();

                  Navigator.pop(context);
                },

                child: const Text("下一组"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}