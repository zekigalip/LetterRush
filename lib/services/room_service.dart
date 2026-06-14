import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/avatars.dart';
import '../data/bots.dart';
import '../data/word_lists.dart';
import '../models/game_models.dart';
import '../utils/turkish.dart';
import 'scoring_service.dart';

/// Firestore üzerinden oda/oyun durumunu yöneten servis.
///
/// Sunucu fonksiyonu yoktur; oyun akışını (başlat, puanla, sonraki tur)
/// "host" istemci tetikler. Diğer istemciler stream ile dinler.
class RoomService {
  RoomService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final _rng = Random();

  CollectionReference<Map<String, dynamic>> get _rooms => _db.collection('rooms');

  DocumentReference<Map<String, dynamic>> _roundDoc(String code, int round) =>
      _rooms.doc(code).collection('rounds').doc('$round');

  // ---------------------------------------------------------------------------
  // Oda oluşturma / katılma
  // ---------------------------------------------------------------------------

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPRSTUVYZ23456789';
    return List.generate(4, (_) => chars[_rng.nextInt(chars.length)]).join();
  }

  String _newPlayerId() =>
      'p${DateTime.now().microsecondsSinceEpoch}${_rng.nextInt(9999)}';

  /// Yeni oda oluşturur. (kod, oyuncuId) döner.
  Future<({String code, String playerId})> createRoom({
    required String hostName,
    int totalRounds = 5,
    int roundDurationSec = 60,
    int avatarIndex = 0,
    int colorIndex = 0,
    List<String> enabledCategoryKeys = const [],
  }) async {
    // Çakışmayan bir kod bul.
    String code;
    do {
      code = _generateCode();
    } while ((await _rooms.doc(code).get()).exists);

    final playerId = _newPlayerId();
    await _rooms.doc(code).set({
      'hostId': playerId,
      'status': 'lobby',
      'currentLetter': '',
      'currentRound': 0,
      'totalRounds': totalRounds,
      'roundDurationSec': roundDurationSec,
      'enabledCategoryKeys': enabledCategoryKeys,
      'botDifficulty': 'orta',
      'roundEndsAt': null,
      'stoppedBy': null,
      'players': {
        playerId: {
          'name': hostName,
          'score': 0,
          'avatarIndex': avatarIndex,
          'colorIndex': colorIndex,
        },
      },
      'createdAt': FieldValue.serverTimestamp(),
    });
    return (code: code, playerId: playerId);
  }

  /// Mevcut bir odaya katılır. Hata durumunda exception fırlatır.
  Future<String> joinRoom({
    required String code,
    required String name,
    int avatarIndex = 0,
    int colorIndex = 0,
  }) async {
    final ref = _rooms.doc(code.toUpperCase());
    final snap = await ref.get();
    if (!snap.exists) {
      throw RoomException('Bu kodla bir oda bulunamadı.');
    }
    final data = snap.data()!;
    if (data['status'] != 'lobby') {
      throw RoomException('Oyun çoktan başlamış, katılamazsınız.');
    }
    final players = (data['players'] as Map<String, dynamic>?) ?? {};
    if (players.length >= 8) {
      throw RoomException('Oda dolu (en fazla 8 oyuncu).');
    }
    final playerId = _newPlayerId();
    await ref.update({
      'players.$playerId': {
        'name': name,
        'score': 0,
        'avatarIndex': avatarIndex,
        'colorIndex': colorIndex,
      },
    });
    return playerId;
  }

  /// Odaya bir bot oyuncu ekler (host).
  Future<void> addBot(String code) async {
    final ref = _rooms.doc(code);
    final snap = await ref.get();
    if (!snap.exists) return;
    final room = GameRoom.fromSnapshot(snap);
    if (room.players.length >= 8) {
      throw RoomException('Oda dolu (en fazla 8 oyuncu).');
    }
    final usedNames =
        room.players.values.map((p) => p.name).toSet();
    final available =
        BotNames.names.where((n) => !usedNames.contains(n)).toList();
    final name = available.isNotEmpty
        ? available[_rng.nextInt(available.length)]
        : 'Bot ${room.players.length}';
    final botId = 'bot${DateTime.now().microsecondsSinceEpoch}${_rng.nextInt(999)}';
    await ref.update({
      'players.$botId': {
        'name': name,
        'score': 0,
        'avatarIndex': _rng.nextInt(Avatars.emojis.length),
        'colorIndex': _rng.nextInt(Avatars.colors.length),
        'isBot': true,
      },
    });
  }

  /// Bir botu odadan çıkarır (host).
  Future<void> removeBot(String code, String botId) async {
    await _rooms.doc(code).update({'players.$botId': FieldValue.delete()});
  }

  /// Bot zorluğunu ayarlar: 'kolay' | 'orta' | 'zor'.
  Future<void> setBotDifficulty(String code, String difficulty) async {
    await _rooms.doc(code).update({'botDifficulty': difficulty});
  }

  /// Bot sayısını hedeflenen değere getirir (ekler veya çıkarır).
  Future<void> setBotCount(String code, int count) async {
    final snap = await _rooms.doc(code).get();
    if (!snap.exists) return;
    final room = GameRoom.fromSnapshot(snap);
    final maxBots = 8 - room.humanCount;
    final target = count.clamp(0, maxBots);
    final bots = room.players.values.where((p) => p.isBot).toList();
    if (target > bots.length) {
      for (var i = 0; i < target - bots.length; i++) {
        await addBot(code);
      }
    } else if (target < bots.length) {
      final update = <String, dynamic>{};
      for (final b in bots.take(bots.length - target)) {
        update['players.${b.id}'] = FieldValue.delete();
      }
      await _rooms.doc(code).update(update);
    }
  }

  /// Host lobi ayarlarını günceller.
  Future<void> updateSettings({
    required String code,
    required int totalRounds,
    required int roundDurationSec,
    required List<String> enabledCategoryKeys,
  }) async {
    await _rooms.doc(code).update({
      'totalRounds': totalRounds,
      'roundDurationSec': roundDurationSec,
      'enabledCategoryKeys': enabledCategoryKeys,
    });
  }

  /// Odadan ayrılır. Host ayrılırsa oda silinir.
  Future<void> leaveRoom({
    required String code,
    required String playerId,
  }) async {
    final ref = _rooms.doc(code);
    final snap = await ref.get();
    if (!snap.exists) return;
    final room = GameRoom.fromSnapshot(snap);
    if (room.isHost(playerId)) {
      await ref.delete();
    } else {
      await ref.update({'players.$playerId': FieldValue.delete()});
    }
  }

  // ---------------------------------------------------------------------------
  // Stream'ler
  // ---------------------------------------------------------------------------

  Stream<GameRoom?> roomStream(String code) {
    return _rooms.doc(code).snapshots().map((doc) {
      if (!doc.exists) return null;
      return GameRoom.fromSnapshot(doc);
    });
  }

  /// Oylama verisi: oylanacak cevaplar + her cevabın oyları.
  Stream<VotingData> votingStream(String code, int round) {
    return _roundDoc(code, round).snapshots().map((doc) {
      final data = doc.data() ?? {};
      final rawVotable = (data['votable'] as List<dynamic>?) ?? [];
      final votable = rawVotable
          .map((e) => VotableAnswer.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      final rawVotes = (data['votes'] as Map<String, dynamic>?) ?? {};
      final votes = <String, Map<String, bool>>{};
      rawVotes.forEach((answerKey, voterMap) {
        votes[answerKey] = (voterMap as Map<String, dynamic>)
            .map((voter, v) => MapEntry(voter, v == true));
      });
      return VotingData(votable: votable, votes: votes);
    });
  }

  Stream<Map<String, PlayerAnswer>> answersStream(String code, int round) {
    return _roundDoc(code, round).snapshots().map((doc) {
      final data = doc.data();
      if (data == null) return <String, PlayerAnswer>{};
      final raw = (data['answers'] as Map<String, dynamic>?) ?? {};
      return raw.map(
        (pid, value) => MapEntry(
          pid,
          PlayerAnswer.fromMap(pid, Map<String, dynamic>.from(value as Map)),
        ),
      );
    });
  }

  // ---------------------------------------------------------------------------
  // Oyun akışı (host tetikler)
  // ---------------------------------------------------------------------------

  String _randomLetter(Set<String> exclude) {
    final pool = oyunHarfleri.where((l) => !exclude.contains(l)).toList();
    final list = pool.isEmpty ? oyunHarfleri : pool;
    return list[_rng.nextInt(list.length)];
  }

  /// Oyunu başlatır: ilk turu kurar.
  Future<void> startGame(String code, {int roundDurationSec = 60}) async {
    final snap = await _rooms.doc(code).get();
    if (!snap.exists) return;
    final room = GameRoom.fromSnapshot(snap);
    final letter = _randomLetter({});
    await _roundDoc(code, 1).set({'answers': {}, 'letter': letter});
    await _rooms.doc(code).update({
      'status': 'playing',
      'currentLetter': letter,
      'currentRound': 1,
      'stoppedBy': null,
      'roundEndsAt': Timestamp.fromDate(
        DateTime.now().add(Duration(seconds: roundDurationSec)),
      ),
    });
    await _writeBotAnswers(code, 1, letter, room);
  }

  // ---------------------------------------------------------------------------
  // Botlar (host istemcisi sürer)
  // ---------------------------------------------------------------------------

  /// Zorluğa göre bot beceri aralığı (boş bırakmama olasılığı).
  (double, double) _skillRange(String difficulty) {
    switch (difficulty) {
      case 'kolay':
        return (0.30, 0.55);
      case 'zor':
        return (0.92, 1.0);
      case 'orta':
      default:
        return (0.60, 0.85);
    }
  }

  /// Bot için bir kategoride harfe uygun rastgele kelime seçer.
  /// [skill] olasılıkla bot bazen boş bırakır.
  String _pickBotWord(String letter, Category c, double skill) {
    final list = WordLists.forCategory(c.key)
        .where((w) => startsWithLetterTr(w, letter))
        .toList();
    if (list.isEmpty) return '';
    if (_rng.nextDouble() > skill) return ''; // bot bazen bulamaz
    return list[_rng.nextInt(list.length)];
  }

  /// Odadaki tüm botlar için cevap üretip yazar.
  Future<void> _writeBotAnswers(
    String code,
    int round,
    String letter,
    GameRoom room,
  ) async {
    final bots = room.players.values.where((p) => p.isBot).toList();
    if (bots.isEmpty) return;
    final cats = room.categories;
    final range = _skillRange(room.botDifficulty);
    for (final bot in bots) {
      final skill = range.$1 + _rng.nextDouble() * (range.$2 - range.$1);
      final answers = <String, String>{
        for (final c in cats) c.key: _pickBotWord(letter, c, skill),
      };
      await submitAnswers(
        code: code,
        round: round,
        playerId: bot.id,
        answer:
            PlayerAnswer(playerId: bot.id, answers: answers, submitted: true),
      );
    }
  }

  /// Bir oyuncunun cevaplarını günceller (canlı kaydedilir).
  Future<void> submitAnswers({
    required String code,
    required int round,
    required String playerId,
    required PlayerAnswer answer,
  }) async {
    await _roundDoc(code, round).set({
      'answers': {playerId: answer.toInputMap()},
    }, SetOptions(merge: true));
  }

  /// "STOP" — turu erken bitirir. Süreyi şimdiye çeker.
  Future<void> callStop({
    required String code,
    required String playerId,
  }) async {
    await _rooms.doc(code).update({
      'stoppedBy': playerId,
      'roundEndsAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// Odadaki tüm oyuncuların cevaplarını (boşlar dahil) okur.
  Future<Map<String, PlayerAnswer>> _readAnswers(
    GameRoom room,
    DocumentReference<Map<String, dynamic>> roundRef,
  ) async {
    final roundSnap = await roundRef.get();
    final rawAnswers =
        (roundSnap.data()?['answers'] as Map<String, dynamic>?) ?? {};
    final answers = <String, PlayerAnswer>{};
    for (final pid in room.players.keys) {
      final raw = rawAnswers[pid];
      answers[pid] = raw == null
          ? PlayerAnswer(playerId: pid)
          : PlayerAnswer.fromMap(pid, Map<String, dynamic>.from(raw as Map));
    }
    return answers;
  }

  /// Tur sonu (host): şüpheli cevap varsa oylamaya, yoksa doğrudan sonuca geçer.
  Future<void> endRound(String code) async {
    final roomSnap = await _rooms.doc(code).get();
    if (!roomSnap.exists) return;
    final room = GameRoom.fromSnapshot(roomSnap);
    if (room.status != RoomStatus.playing) return; // tekrarı önle

    final roundRef = _roundDoc(code, room.currentRound);
    final answers = await _readAnswers(room, roundRef);

    final votable =
        ScoringService.votableAnswers(room.currentLetter, answers);

    if (votable.isEmpty) {
      // Oylanacak cevap yok → doğrudan puanla.
      await _scoreAndReveal(code, room, roundRef, answers, const {});
      return;
    }

    // Oylamaya geç. Botlar da oy versin (%60 kabul eğilimi).
    final bots = room.players.values.where((p) => p.isBot).toList();
    final votes = <String, dynamic>{};
    for (final v in votable) {
      final vmap = <String, bool>{
        for (final bot in bots) bot.id: _rng.nextDouble() < 0.6,
      };
      if (vmap.isNotEmpty) votes[v.key] = vmap;
    }
    await roundRef.set({
      'votable': votable.map((v) => v.toMap()).toList(),
      'votes': votes,
    }, SetOptions(merge: true));
    await _rooms.doc(code).update({'status': 'voting'});
  }

  /// Bir oyuncunun bir cevaba oyu (kabul/ret).
  Future<void> castVote({
    required String code,
    required int round,
    required String voterId,
    required String answerKey,
    required bool approve,
  }) async {
    await _roundDoc(code, round).set({
      'votes': {
        answerKey: {voterId: approve},
      },
    }, SetOptions(merge: true));
  }

  /// Oyları sayar, kabul edilenleri geçerli sayıp puanlar (host).
  /// Kural: kabul oyu >= ret oyu ise cevap geçerli sayılır.
  Future<void> tallyVotesAndReveal(String code) async {
    final roomSnap = await _rooms.doc(code).get();
    if (!roomSnap.exists) return;
    final room = GameRoom.fromSnapshot(roomSnap);
    if (room.status != RoomStatus.voting) return;

    final roundRef = _roundDoc(code, room.currentRound);
    final roundSnap = await roundRef.get();
    final data = roundSnap.data() ?? {};
    final rawVotes = (data['votes'] as Map<String, dynamic>?) ?? {};

    final accepted = <String>{};
    rawVotes.forEach((answerKey, voterMap) {
      var approvals = 0;
      var rejections = 0;
      (voterMap as Map<String, dynamic>).forEach((_, v) {
        if (v == true) {
          approvals++;
        } else {
          rejections++;
        }
      });
      if (approvals >= rejections) accepted.add(answerKey);
    });

    final answers = await _readAnswers(room, roundRef);
    await _scoreAndReveal(code, room, roundRef, answers, accepted);
  }

  /// Cevapları puanlar, skorları yazar ve durumu 'reveal' yapar.
  Future<void> _scoreAndReveal(
    String code,
    GameRoom room,
    DocumentReference<Map<String, dynamic>> roundRef,
    Map<String, PlayerAnswer> answers,
    Set<String> acceptedKeys,
  ) async {
    final scored = ScoringService.scoreRound(
      room.currentLetter,
      answers,
      acceptedKeys: acceptedKeys,
    );

    final answersUpdate = <String, dynamic>{};
    scored.forEach((pid, s) {
      answersUpdate['answers.$pid.scores'] = s.scores;
      answersUpdate['answers.$pid.total'] = s.total;
    });
    if (answersUpdate.isNotEmpty) {
      await roundRef.update(answersUpdate);
    }

    final roomUpdate = <String, dynamic>{'status': 'reveal'};
    scored.forEach((pid, s) {
      final current = room.players[pid]?.score ?? 0;
      roomUpdate['players.$pid.score'] = current + s.total;
    });
    await _rooms.doc(code).update(roomUpdate);
  }

  /// Sonraki tura geçer ya da oyunu bitirir (host).
  Future<void> nextRound(String code) async {
    final roomSnap = await _rooms.doc(code).get();
    if (!roomSnap.exists) return;
    final room = GameRoom.fromSnapshot(roomSnap);

    if (room.currentRound >= room.totalRounds) {
      await _rooms.doc(code).update({'status': 'finished'});
      return;
    }

    final nextRound = room.currentRound + 1;
    // Önceki turlarda kullanılan harfleri topla.
    final used = <String>{room.currentLetter};
    final letter = _randomLetter(used);

    await _roundDoc(code, nextRound).set({'answers': {}, 'letter': letter});
    await _rooms.doc(code).update({
      'status': 'playing',
      'currentLetter': letter,
      'currentRound': nextRound,
      'stoppedBy': null,
      'roundEndsAt': Timestamp.fromDate(
        DateTime.now().add(Duration(seconds: room.roundDurationSec)),
      ),
    });
    await _writeBotAnswers(code, nextRound, letter, room);
  }

  /// Oyunu yeniden başlatır (lobiye döner, skorları sıfırlar) — host.
  Future<void> restartGame(String code) async {
    final roomSnap = await _rooms.doc(code).get();
    if (!roomSnap.exists) return;
    final room = GameRoom.fromSnapshot(roomSnap);
    final update = <String, dynamic>{
      'status': 'lobby',
      'currentLetter': '',
      'currentRound': 0,
      'stoppedBy': null,
      'roundEndsAt': null,
    };
    for (final pid in room.players.keys) {
      update['players.$pid.score'] = 0;
    }
    await _rooms.doc(code).update(update);
  }
}

class RoomException implements Exception {
  final String message;
  RoomException(this.message);
  @override
  String toString() => message;
}
