/// 单词数据模型
///
/// 包含单词的完整信息，包括释义、词性、例句、同义词等
class Word {
  final String word;
  final String meaning;
  final String? partOfSpeech;
  final String? example;
  final String? exampleTranslation;
  final String? synonyms;
  final String? antonyms;
  final String? derivatives;
  final String? collocations;
  final String? clozeExample;

  const Word({
    required this.word,
    required this.meaning,
    this.partOfSpeech,
    this.example,
    this.exampleTranslation,
    this.synonyms,
    this.antonyms,
    this.derivatives,
    this.collocations,
    this.clozeExample,
  });

  factory Word.fromJson(Map<String, dynamic> json) {
    return Word(
      word: json['word'],
      meaning: json['meaning'],
      partOfSpeech: json['partOfSpeech'],
      example: json['example'],
      exampleTranslation: json['exampleTranslation'],
      synonyms: json['synonyms'],
      antonyms: json['antonyms'],
      derivatives: json['derivatives'],
      collocations: json['collocations'],
      clozeExample: json['clozeExample'],
    );
  }
}