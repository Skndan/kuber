import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

/// Budgeting words the emoji keyword data does not know about.
const _aliases = {
  '🏠': ['rent', 'mortgage', 'home'],
  '💰': ['salary', 'income', 'savings', 'bonus'],
  '🛒': ['grocery', 'groceries', 'supermarket'],
  '⛽': ['petrol', 'diesel', 'gas'],
  '🏦': ['loan', 'emi', 'bank'],
  '🛡️': ['insurance', 'policy'],
  '🧾': ['bill', 'tax', 'receipt', 'expense'],
  '🚗': ['car'],
  '📱': ['recharge', 'mobile', 'phone'],
  '💼': ['business', 'office', 'work'],
  '📈': ['investment', 'stock', 'mutual fund'],
  '💡': ['utility', 'utilities', 'electricity'],
  '🌐': ['wifi', 'broadband', 'internet'],
  '✂️': ['haircut', 'salon'],
  '🧺': ['laundry'],
  '🎓': ['tuition', 'fees', 'education'],
  '📺': ['subscription', 'streaming'],
  '🤝': ['donation', 'charity'],
  '🐶': ['pet'],
  '🏋️': ['gym', 'fitness'],
};

/// Icons the starter categories use that the package data leaves out.
const _missingEmojis = {
  Category.OBJECTS: [Emoji('🛒', 'cart | shopping | trolley')],
  Category.ACTIVITIES: [
    Emoji('🏋️', 'exercise | fitness | gym | weight | workout'),
  ],
};

final List<CategoryEmoji> categoryIconEmojis = [
  for (final section in emojiSetEnglish)
    CategoryEmoji(section.category, [
      ...?_missingEmojis[section.category],
      ...section.emoji,
    ]),
];

const _ignoredNameWords = {'and', 'the', 'for', 'my'};

final _separator = RegExp('[^a-z0-9]+');

/// Emoji with and without the variation selector look the same on screen.
String normalizeEmoji(String emoji) => emoji.replaceAll('\uFE0F', '');

class EmojiSearch {
  EmojiSearch(List<CategoryEmoji> sections)
    : _entries = [
        for (final section in sections)
          for (final emoji in section.emoji) _Entry(emoji),
      ];

  final List<_Entry> _entries;

  /// Emojis matching every word in [query], best matches first.
  List<String> find(String query) =>
      _rank(_words(query), (matched, total) => matched == total);

  /// Emojis matching any meaningful word in a category [name].
  List<String> suggest(String name, {int limit = 12}) {
    final words = [
      for (final word in _words(name))
        if (word.length > 2 && !_ignoredNameWords.contains(word)) word,
    ];
    return _rank(words, (matched, _) => matched > 0).take(limit).toList();
  }

  static List<String> _words(String text) => [
    for (final word in text.toLowerCase().split(_separator))
      if (word.isNotEmpty) word,
  ];

  List<String> _rank(
    List<String> words,
    bool Function(int matched, int total) accept,
  ) {
    if (words.isEmpty) return const [];
    final hits = <({String emoji, int score, int order})>[];
    for (final (order, entry) in _entries.indexed) {
      final scores = words.map(entry.score).where((score) => score > 0);
      if (!accept(scores.length, words.length)) continue;
      hits.add((
        emoji: entry.emoji,
        score: scores.fold(0, (sum, score) => sum + score),
        order: order,
      ));
    }
    hits.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      return byScore != 0 ? byScore : a.order.compareTo(b.order);
    });
    return [for (final hit in hits) hit.emoji];
  }
}

class _Entry {
  _Entry(Emoji source)
    : emoji = source.emoji,
      _aliasWords = _aliases[source.emoji] ?? const [],
      _phrases = source.name.toLowerCase().split(' | ').toSet(),
      _keywords = source.name.toLowerCase().split(_separator).toSet();

  final String emoji;
  final List<String> _aliasWords;
  final Set<String> _phrases;
  final Set<String> _keywords;

  int score(String word) {
    final direct = _score(word);
    if (direct > 0 || word.length < 4 || !word.endsWith('s')) return direct;
    return _score(word.substring(0, word.length - 1));
  }

  int _score(String word) {
    if (_aliasWords.contains(word)) return 5;
    if (_phrases.contains(word)) return 4;
    if (_keywords.contains(word)) return 3;
    if (_aliasWords.any((alias) => alias.startsWith(word))) return 2;
    if (_keywords.any((keyword) => keyword.startsWith(word))) return 1;
    return 0;
  }
}
