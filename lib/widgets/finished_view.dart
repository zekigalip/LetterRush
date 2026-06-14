import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../services/room_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import 'player_avatar.dart';

/// Oyun sonu: nihai puan tablosu ve kazanan.
class FinishedView extends StatefulWidget {
  final GameRoom room;
  final String playerId;
  final RoomService service;

  const FinishedView({
    super.key,
    required this.room,
    required this.playerId,
    required this.service,
  });

  @override
  State<FinishedView> createState() => _FinishedViewState();
}

class _FinishedViewState extends State<FinishedView> {
  GameRoom get room => widget.room;
  String get playerId => widget.playerId;
  RoomService get service => widget.service;
  bool get _isHost => room.isHost(playerId);

  @override
  void initState() {
    super.initState();
    SoundService.instance.win();
  }

  @override
  Widget build(BuildContext context) {
    final players = room.sortedPlayers;
    final winner = players.isNotEmpty ? players.first : null;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          const Center(child: Text('🏆', style: TextStyle(fontSize: 56))),
          const SizedBox(height: 8),
          Center(
            child: Text(
              winner == null ? 'Oyun Bitti' : '${winner.name} kazandı!',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.separated(
              itemCount: players.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final p = players[i];
                final isMe = p.id == playerId;
                final medal = switch (i) {
                  0 => '🥇',
                  1 => '🥈',
                  2 => '🥉',
                  _ => '  ',
                };
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: i == 0
                        ? AppTheme.secondary.withValues(alpha: 0.18)
                        : AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: isMe
                        ? Border.all(color: AppTheme.primary, width: 2)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Text(medal, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      PlayerAvatar(player: p, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p.name + (isMe ? ' (sen)' : ''),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${p.score}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Text('puan', style: TextStyle(color: Colors.white54)),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_isHost)
            ElevatedButton.icon(
              onPressed: () => service.restartGame(room.code),
              icon: const Icon(Icons.replay),
              label: const Text('Tekrar Oyna'),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.home),
            label: const Text('Ana Menü'),
          ),
        ],
      ),
    );
  }
}
