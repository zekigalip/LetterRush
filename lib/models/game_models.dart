import 'package:cloud_firestore/cloud_firestore.dart';

/// Oyun kategorileri — sıralı ve etiket/emoji bilgisiyle.
enum Category {
  hayvan('hayvan', 'Hayvan', '🐾'),
  bitki('bitki', 'Bitki', '🌿'),
  sehir('sehir', 'Şehir', '🏙️'),
  isim('isim', 'İsim', '👤'),
  esya('esya', 'Eşya', '📦'),
  ulke('ulke', 'Ülke', '🌍');

  const Category(this.key, this.label, this.emoji);
  final String key;
  final String label;
  final String emoji;
}

/// Oda durumları.
enum RoomStatus { lobby, playing, voting, reveal, finished, unknown }

RoomStatus _statusFrom(String? s) {
  switch (s) {
    case 'lobby':
      return RoomStatus.lobby;
    case 'playing':
      return RoomStatus.playing;
    case 'voting':
      return RoomStatus.voting;
    case 'reveal':
      return RoomStatus.reveal;
    case 'finished':
      return RoomStatus.finished;
    default:
      return RoomStatus.unknown;
  }
}

/// Oylamaya giren bir cevap (listede yok ama harfe uygun).
class VotableAnswer {
  final String playerId;
  final String categoryKey;
  final String text;

  const VotableAnswer({
    required this.playerId,
    required this.categoryKey,
    required this.text,
  });

  /// Oy anahtarı: cevabı benzersiz tanımlar.
  String get key => '${playerId}__$categoryKey';

  Category get category =>
      Category.values.firstWhere((c) => c.key == categoryKey);

  factory VotableAnswer.fromMap(Map<String, dynamic> m) => VotableAnswer(
        playerId: (m['p'] ?? '') as String,
        categoryKey: (m['c'] ?? '') as String,
        text: (m['t'] ?? '') as String,
      );

  Map<String, dynamic> toMap() => {'p': playerId, 'c': categoryKey, 't': text};
}

/// Oylama anlık durumu: oylanacak cevaplar ve verilen oylar.
class VotingData {
  final List<VotableAnswer> votable;
  final Map<String, Map<String, bool>> votes; // answerKey -> (voterId -> kabul)

  const VotingData({this.votable = const [], this.votes = const {}});

  int approvalsFor(String answerKey) =>
      votes[answerKey]?.values.where((v) => v).length ?? 0;

  int rejectionsFor(String answerKey) =>
      votes[answerKey]?.values.where((v) => !v).length ?? 0;

  bool hasVoted(String answerKey, String voterId) =>
      votes[answerKey]?.containsKey(voterId) ?? false;

  bool? voteOf(String answerKey, String voterId) => votes[answerKey]?[voterId];
}

/// Odadaki bir oyuncu.
class Player {
  final String id;
  final String name;
  final int score;
  final int avatarIndex;
  final int colorIndex;
  final bool isBot;

  const Player({
    required this.id,
    required this.name,
    this.score = 0,
    this.avatarIndex = 0,
    this.colorIndex = 0,
    this.isBot = false,
  });

  factory Player.fromMap(String id, Map<String, dynamic> map) {
    return Player(
      id: id,
      name: (map['name'] ?? 'Oyuncu') as String,
      score: (map['score'] ?? 0) as int,
      avatarIndex: (map['avatarIndex'] ?? 0) as int,
      colorIndex: (map['colorIndex'] ?? 0) as int,
      isBot: (map['isBot'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'score': score,
        'avatarIndex': avatarIndex,
        'colorIndex': colorIndex,
        'isBot': isBot,
      };
}

/// Oda (oyun oturumu) durumu.
class GameRoom {
  final String code;
  final String hostId;
  final RoomStatus status;
  final String currentLetter;
  final int currentRound;
  final int totalRounds;
  final int roundDurationSec;
  final DateTime? roundEndsAt;
  final String? stoppedBy;
  final Map<String, Player> players;
  final List<String> enabledCategoryKeys;
  final String botDifficulty; // 'kolay' | 'orta' | 'zor'

  const GameRoom({
    required this.code,
    required this.hostId,
    required this.status,
    required this.currentLetter,
    required this.currentRound,
    required this.totalRounds,
    required this.roundDurationSec,
    required this.roundEndsAt,
    required this.stoppedBy,
    required this.players,
    required this.enabledCategoryKeys,
    required this.botDifficulty,
  });

  int get botCount => players.values.where((p) => p.isBot).length;
  int get humanCount => players.values.where((p) => !p.isBot).length;

  /// Etkin kategoriler (varsayılan: hepsi), sabit sırayla.
  List<Category> get categories {
    if (enabledCategoryKeys.isEmpty) return Category.values;
    return Category.values
        .where((c) => enabledCategoryKeys.contains(c.key))
        .toList();
  }

  factory GameRoom.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawPlayers = (data['players'] as Map<String, dynamic>?) ?? {};
    final players = <String, Player>{};
    rawPlayers.forEach((id, value) {
      players[id] = Player.fromMap(id, Map<String, dynamic>.from(value as Map));
    });
    return GameRoom(
      code: doc.id,
      hostId: (data['hostId'] ?? '') as String,
      status: _statusFrom(data['status'] as String?),
      currentLetter: (data['currentLetter'] ?? '') as String,
      currentRound: (data['currentRound'] ?? 0) as int,
      totalRounds: (data['totalRounds'] ?? 5) as int,
      roundDurationSec: (data['roundDurationSec'] ?? 60) as int,
      roundEndsAt: (data['roundEndsAt'] as Timestamp?)?.toDate(),
      stoppedBy: data['stoppedBy'] as String?,
      players: players,
      enabledCategoryKeys:
          (data['enabledCategoryKeys'] as List<dynamic>?)?.cast<String>() ??
              const [],
      botDifficulty: (data['botDifficulty'] ?? 'orta') as String,
    );
  }

  bool isHost(String playerId) => playerId == hostId;

  List<Player> get sortedPlayers {
    final list = players.values.toList();
    list.sort((a, b) => b.score.compareTo(a.score));
    return list;
  }
}

/// Bir oyuncunun bir turdaki cevapları ve puanları.
class PlayerAnswer {
  final String playerId;
  final Map<String, String> answers; // kategori anahtarı -> cevap
  final bool submitted;
  final Map<String, int> scores; // kategori anahtarı -> puan
  final int total;

  const PlayerAnswer({
    required this.playerId,
    this.answers = const {},
    this.submitted = false,
    this.scores = const {},
    this.total = 0,
  });

  factory PlayerAnswer.fromMap(String playerId, Map<String, dynamic> map) {
    final rawScores = (map['scores'] as Map<String, dynamic>?) ?? {};
    final answers = <String, String>{};
    for (final c in Category.values) {
      answers[c.key] = (map[c.key] ?? '') as String;
    }
    return PlayerAnswer(
      playerId: playerId,
      answers: answers,
      submitted: (map['submitted'] ?? false) as bool,
      scores: rawScores.map((k, v) => MapEntry(k, (v ?? 0) as int)),
      total: (map['total'] ?? 0) as int,
    );
  }

  String answerFor(Category c) => answers[c.key] ?? '';

  Map<String, dynamic> toInputMap() => {
        for (final c in Category.values) c.key: answers[c.key] ?? '',
        'submitted': submitted,
      };
}
