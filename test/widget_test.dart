// Yerel puanlama mantığının testleri (Firebase gerektirmez).

import 'package:flutter_test/flutter_test.dart';
import 'package:hayvan_bitki_sehir/models/game_models.dart';
import 'package:hayvan_bitki_sehir/services/scoring_service.dart';

void main() {
  group('ScoringService.isValid', () {
    test('listede olan ve harfle başlayan cevap geçerli', () {
      expect(ScoringService.isValid('Aslan', 'A', Category.hayvan), isTrue);
      expect(ScoringService.isValid('ankara', 'A', Category.sehir), isTrue);
      expect(ScoringService.isValid('Armut', 'A', Category.bitki), isTrue);
    });

    test('yanlış harfle başlayan cevap geçersiz', () {
      expect(ScoringService.isValid('Kedi', 'A', Category.hayvan), isFalse);
    });

    test('listede olmayan cevap geçersiz', () {
      expect(ScoringService.isValid('Asdfg', 'A', Category.hayvan), isFalse);
    });

    test('boş cevap geçersiz', () {
      expect(ScoringService.isValid('', 'A', Category.hayvan), isFalse);
    });
  });

  group('ScoringService.scoreRound', () {
    test('benzersiz cevap 10, paylaşılan cevap 5, geçersiz 0 puan', () {
      final answers = {
        'p1': const PlayerAnswer(
          playerId: 'p1',
          answers: {
            'hayvan': 'Aslan', // p2 ile aynı -> 5
            'bitki': 'Armut', // benzersiz -> 10
            'sehir': 'Xyz', // geçersiz -> 0
          },
        ),
        'p2': const PlayerAnswer(
          playerId: 'p2',
          answers: {
            'hayvan': 'aslan', // p1 ile aynı -> 5
            'bitki': 'Ayva', // benzersiz -> 10
            'sehir': 'Ankara', // benzersiz -> 10
          },
        ),
      };
      final result = ScoringService.scoreRound('A', answers);
      expect(result['p1']!.scores['hayvan'], 5);
      expect(result['p1']!.scores['bitki'], 10);
      expect(result['p1']!.scores['sehir'], 0);
      expect(result['p1']!.total, 15);
      expect(result['p2']!.total, 25);
    });
  });

  group('Oylama mantığı', () {
    test('listede olmayan ama harfe uygun cevap oylamaya girer', () {
      // "Astronot" listede yok ama A ile başlıyor -> oylanmalı
      expect(
        ScoringService.needsVoting('Astronot', 'A', Category.hayvan),
        isTrue,
      );
      // "Aslan" listede var -> oylama gerekmez
      expect(
        ScoringService.needsVoting('Aslan', 'A', Category.hayvan),
        isFalse,
      );
      // Yanlış harf -> oylama yok (doğrudan geçersiz)
      expect(
        ScoringService.needsVoting('Kedi', 'A', Category.hayvan),
        isFalse,
      );
    });

    test('oyla kabul edilen cevap puan alır', () {
      final answers = {
        'p1': const PlayerAnswer(
          playerId: 'p1',
          answers: {'hayvan': 'Albatros2000'}, // listede yok, harfe uygun
        ),
      };
      // Oysuz: geçersiz, 0 puan
      final noVote = ScoringService.scoreRound('A', answers);
      expect(noVote['p1']!.scores['hayvan'], 0);

      // Oyla kabul: benzersiz -> 10 puan
      final voted = ScoringService.scoreRound(
        'A',
        answers,
        acceptedKeys: {'p1__hayvan'},
      );
      expect(voted['p1']!.scores['hayvan'], 10);
    });
  });
}
