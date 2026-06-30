import 'package:flutter/material.dart';

import '../../models/word.dart';
import '../../services/word_service.dart';
import '../../widgets/page_header.dart';
import '../../pages/word_detail_page.dart';

/// 词库页面
///
/// 展示所有单词列表，支持按单词或中文释义搜索。
class VocabularyPage extends StatefulWidget {
  const VocabularyPage({super.key});

  @override
  State<VocabularyPage> createState() => _VocabularyPageState();
}

class _VocabularyPageState extends State<VocabularyPage> {
  late Future<List<Word>> _futureWords;
  final TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _futureWords = WordService.loadWords();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const PageHeader(title: '词库'),
            const SizedBox(height: 20),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜索单词或中文释义',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchText.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchText = '';
                            _searchController.clear();
                          });
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _searchText = value),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: FutureBuilder<List<Word>>(
                future: _futureWords,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('错误：${snapshot.error}'));
                  }

                  final words = snapshot.data!;
                  final filtered = words.where((word) {
                    if (_searchText.isEmpty) return true;
                    return word.word.toLowerCase().contains(
                              _searchText.toLowerCase(),
                            ) ||
                        word.meaning.contains(_searchText);
                  }).toList();

                  return ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final word = filtered[index];
                      return Card(
                        child: ListTile(
                          title: Text(word.word),
                          subtitle: Text(word.meaning),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    WordDetailPage(word: word),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
