import '../data/word_lists.dart';
import '../models/game_models.dart';
import '../utils/turkish.dart';

/// Cevapların geçerliliğini ve puanlarını hesaplayan yerel servis.
///
/// Klasik puanlama:
///  * Boş veya geçersiz cevap -> 0 puan
///  * Geçerli ama başka oyuncuyla aynı -> 5 puan
///  * Geçerli ve benzersiz -> 10 puan
class ScoringService {
  static const int uniquePoints = 10;
  static const int sharedPoints = 5;

  /// Cevap, ilgili kelime listesinde bulunuyor mu (harf de uygun).
  /// Otomatik geçerli sayılır.
  static bool isValid(String answer, String letter, Category category) {
    final word = answer.trim();
    if (word.isEmpty) return false;
    if (!startsWithLetterTr(word, letter)) return false;
    final list = WordLists.forCategory(category.key);
    final normalized = normalizeTr(word);
    for (final item in list) {
      if (normalizeTr(item) == normalized) return true;
    }
    return false;
  }

  /// Cevap harfle başlıyor ama listede yok → oylamaya girmeli.
  static bool needsVoting(String answer, String letter, Category category) {
    final word = answer.trim();
    if (word.isEmpty) return false;
    if (!startsWithLetterTr(word, letter)) return false;
    return !isValid(word, letter, category);
  }

  /// Bir cevabın nihai geçerliliği: listede var YA DA oyla kabul edilmiş.
  static bool _finalValid(
    String answer,
    String letter,
    Category category,
    String playerId,
    Set<String> acceptedKeys,
  ) {
    if (isValid(answer, letter, category)) return true;
    if (needsVoting(answer, letter, category)) {
      return acceptedKeys.contains('${playerId}__${category.key}');
    }
    return false;
  }

  /// Bir turdaki tüm oyuncuların cevaplarını puanlar.
  /// [answers] -> playerId bazında girilen cevaplar.
  /// [acceptedKeys] -> oyla kabul edilen cevapların anahtarları
  /// (`${playerId}__${categoryKey}`). Boş geçilirse sadece listedekiler sayılır.
  static Map<String, ScoredAnswer> scoreRound(
    String letter,
    Map<String, PlayerAnswer> answers, {
    Set<String> acceptedKeys = const {},
  }) {
    // Her kategori için nihai-geçerli (normalize) cevapların kaç kez tekrar
    // ettiğini sayalım.
    final Map<Category, Map<String, int>> counts = {
      for (final c in Category.values) c: <String, int>{},
    };

    answers.forEach((playerId, answer) {
      for (final c in Category.values) {
        final raw = answer.answerFor(c);
        if (_finalValid(raw, letter, c, playerId, acceptedKeys)) {
          final key = normalizeTr(raw);
          counts[c]![key] = (counts[c]![key] ?? 0) + 1;
        }
      }
    });

    final result = <String, ScoredAnswer>{};
    answers.forEach((playerId, answer) {
      final scores = <String, int>{};
      var total = 0;
      for (final c in Category.values) {
        final raw = answer.answerFor(c);
        int points = 0;
        if (_finalValid(raw, letter, c, playerId, acceptedKeys)) {
          final key = normalizeTr(raw);
          final n = counts[c]![key] ?? 1;
          points = n > 1 ? sharedPoints : uniquePoints;
        }
        scores[c.key] = points;
        total += points;
      }
      result[playerId] = ScoredAnswer(scores: scores, total: total);
    });

    return result;
  }

  /// Verilen cevaplardan oylamaya girecek olanları (listede yok, harfe uygun)
  /// çıkarır.
  static List<VotableAnswer> votableAnswers(
    String letter,
    Map<String, PlayerAnswer> answers,
  ) {
    final result = <VotableAnswer>[];
    answers.forEach((playerId, answer) {
      for (final c in Category.values) {
        final raw = answer.answerFor(c).trim();
        if (needsVoting(raw, letter, c)) {
          result.add(VotableAnswer(
            playerId: playerId,
            categoryKey: c.key,
            text: raw,
          ));
        }
      }
    });
    return result;
  }
}

/// Tek oyuncunun bir turdaki puan sonucu.
class ScoredAnswer {
  final Map<String, int> scores;
  final int total;
  const ScoredAnswer({required this.scores, required this.total});
}
