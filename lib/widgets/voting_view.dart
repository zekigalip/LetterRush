import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../services/room_service.dart';
import '../theme/app_theme.dart';

/// Oylama ekranı: listede olmayan (şüpheli) cevapları oyuncular onaylar/reddeder.
class VotingView extends StatelessWidget {
  final GameRoom room;
  final String playerId;
  final RoomService service;

  const VotingView({
    super.key,
    required this.room,
    required this.playerId,
    required this.service,
  });

  bool get _isHost => room.isHost(playerId);

  String _playerName(String id) => room.players[id]?.name ?? 'Oyuncu';

  Category _category(String key) =>
      Category.values.firstWhere((c) => c.key == key);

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
              const Icon(Icons.how_to_vote, color: AppTheme.secondary),
              const SizedBox(width: 8),
              const Text(
                'Oylama',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 8),
              Text(
                'Harf: ${room.currentLetter}',
                style: const TextStyle(fontSize: 16, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Listede olmayan cevaplar — geçerli mi?',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<VotingData>(
              stream: service.votingStream(room.code, room.currentRound),
              builder: (context, snapshot) {
                final data = snapshot.data;
                if (data == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (data.votable.isEmpty) {
                  return const Center(
                    child: Text('Oylanacak cevap yok.'),
                  );
                }
                return ListView.separated(
                  itemCount: data.votable.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final item = data.votable[i];
                    final category = _category(item.categoryKey);
                    final color = AppTheme.categoryColor(item.categoryKey);
                    final isOwn = item.playerId == playerId;
                    final myVote = data.voteOf(item.key, playerId);
                    return _VoteCard(
                      ownerName: _playerName(item.playerId),
                      isOwn: isOwn,
                      category: category,
                      color: color,
                      text: item.text,
                      approvals: data.approvalsFor(item.key),
                      rejections: data.rejectionsFor(item.key),
                      myVote: myVote,
                      onVote: isOwn
                          ? null
                          : (approve) => service.castVote(
                                code: room.code,
                                round: room.currentRound,
                                voterId: playerId,
                                answerKey: item.key,
                                approve: approve,
                              ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (_isHost)
            ElevatedButton.icon(
              onPressed: () => service.tallyVotesAndReveal(room.code),
              icon: const Icon(Icons.gavel),
              label: const Text('Oyları Say ve Sonucu Göster'),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'Oyunu kullan; kurucu oylamayı bitirecek...',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70),
              ),
            ),
        ],
      ),
    );
  }
}

class _VoteCard extends StatelessWidget {
  final String ownerName;
  final bool isOwn;
  final Category category;
  final Color color;
  final String text;
  final int approvals;
  final int rejections;
  final bool? myVote;
  final ValueChanged<bool>? onVote;

  const _VoteCard({
    required this.ownerName,
    required this.isOwn,
    required this.category,
    required this.color,
    required this.text,
    required this.approvals,
    required this.rejections,
    required this.myVote,
    required this.onVote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(category.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                category.label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                isOwn ? 'senin cevabın' : ownerName,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            text,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _Tally(
                icon: Icons.thumb_up,
                count: approvals,
                color: AppTheme.primary,
              ),
              const SizedBox(width: 12),
              _Tally(
                icon: Icons.thumb_down,
                count: rejections,
                color: const Color(0xFFE53935),
              ),
              const Spacer(),
              if (isOwn)
                const Text(
                  'oy veremezsin',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                )
              else ...[
                _VoteButton(
                  approve: false,
                  selected: myVote == false,
                  onTap: () => onVote?.call(false),
                ),
                const SizedBox(width: 10),
                _VoteButton(
                  approve: true,
                  selected: myVote == true,
                  onTap: () => onVote?.call(true),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Tally extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;
  const _Tally({required this.icon, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text('$count', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _VoteButton extends StatelessWidget {
  final bool approve;
  final bool selected;
  final VoidCallback onTap;

  const _VoteButton({
    required this.approve,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = approve ? AppTheme.primary : const Color(0xFFE53935);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Icon(
          approve ? Icons.check : Icons.close,
          color: selected ? Colors.white : color,
          size: 22,
        ),
      ),
    );
  }
}
