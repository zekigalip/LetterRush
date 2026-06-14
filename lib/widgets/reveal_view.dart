import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../services/room_service.dart';
import '../theme/app_theme.dart';
import 'player_avatar.dart';

/// Tur sonu: cevaplar ve puanlar gösterilir; host sonraki tura geçirir.
class RevealView extends StatelessWidget {
  final GameRoom room;
  final String playerId;
  final RoomService service;

  const RevealView({
    super.key,
    required this.room,
    required this.playerId,
    required this.service,
  });

  bool get _isHost => room.isHost(playerId);
  bool get _isLastRound => room.currentRound >= room.totalRounds;

  Color _color(Category c) => AppTheme.categoryColor(c.key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Harf: ', style: TextStyle(fontSize: 18)),
              Text(
                room.currentLetter,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Tur ${room.currentRound}/${room.totalRounds} sonuçları',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<Map<String, PlayerAnswer>>(
              stream: service.answersStream(room.code, room.currentRound),
              builder: (context, snapshot) {
                final answers = snapshot.data ?? {};
                // Skora göre sıralı oyuncular.
                final players = room.sortedPlayers;
                return ListView.separated(
                  itemCount: players.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final p = players[i];
                    final answer = answers[p.id] ??
                        PlayerAnswer(playerId: p.id);
                    return _PlayerResultCard(
                      rank: i + 1,
                      player: p,
                      name: p.name + (p.id == playerId ? ' (sen)' : ''),
                      totalScore: p.score,
                      answer: answer,
                      categories: room.categories,
                      colorFor: _color,
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_isHost)
            ElevatedButton.icon(
              onPressed: () => service.nextRound(room.code),
              icon: Icon(_isLastRound ? Icons.emoji_events : Icons.skip_next),
              label: Text(_isLastRound ? 'Sonuçları Göster' : 'Sonraki Tur'),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Kurucunun devam etmesi bekleniyor...',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlayerResultCard extends StatelessWidget {
  final int rank;
  final Player player;
  final String name;
  final int totalScore;
  final PlayerAnswer answer;
  final List<Category> categories;
  final Color Function(Category) colorFor;

  const _PlayerResultCard({
    required this.rank,
    required this.player,
    required this.name,
    required this.totalScore,
    required this.answer,
    required this.categories,
    required this.colorFor,
  });

  int get _roundTotal => answer.total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('$rank.',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white60)),
              const SizedBox(width: 8),
              PlayerAvatar(player: player, size: 30),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '+$_roundTotal',
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Toplam $totalScore',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final c in categories)
            _AnswerRow(
              category: c,
              color: colorFor(c),
              text: answer.answerFor(c),
              points: answer.scores[c.key] ?? 0,
            ),
        ],
      ),
    );
  }
}

class _AnswerRow extends StatelessWidget {
  final Category category;
  final Color color;
  final String text;
  final int points;

  const _AnswerRow({
    required this.category,
    required this.color,
    required this.text,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    final empty = text.trim().isEmpty;
    final valid = points > 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(category.emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: Text(
              category.label,
              style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              empty ? '—' : text,
              style: TextStyle(
                fontStyle: empty ? FontStyle.italic : FontStyle.normal,
                color: empty ? Colors.white38 : Colors.white,
              ),
            ),
          ),
          Icon(
            valid ? Icons.check_circle : Icons.cancel,
            size: 16,
            color: valid ? AppTheme.primary : Colors.white24,
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 28,
            child: Text(
              '$points',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: valid ? Colors.white : Colors.white38,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
