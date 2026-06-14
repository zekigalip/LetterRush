import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/game_models.dart';
import '../services/deep_link_service.dart';
import '../services/room_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import 'player_avatar.dart';

/// Lobi: oyuncuları bekle, host ayarları yapıp oyunu başlatsın.
class LobbyView extends StatelessWidget {
  final GameRoom room;
  final String playerId;
  final RoomService service;

  const LobbyView({
    super.key,
    required this.room,
    required this.playerId,
    required this.service,
  });

  bool get _isHost => room.isHost(playerId);

  @override
  Widget build(BuildContext context) {
    final players = room.players.values.toList();
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back),
              ),
              const Spacer(),
              const Text(
                'Lobi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                _RoomCodeCard(code: room.code),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.groups, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Oyuncular (${players.length})',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final p in players) ...[
                  _PlayerRow(
                    player: p,
                    isMe: p.id == playerId,
                    isHost: room.isHost(p.id),
                    canRemove: _isHost && p.isBot,
                    onRemove: () => service.removeBot(room.code, p.id),
                  ),
                  const SizedBox(height: 10),
                ],
                if (_isHost) ...[
                  const SizedBox(height: 8),
                  _HostSettings(room: room, service: service),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (_isHost)
            ElevatedButton.icon(
              onPressed: players.isEmpty
                  ? null
                  : () {
                      SoundService.instance.start();
                      service.startGame(
                        room.code,
                        roundDurationSec: room.roundDurationSec,
                      );
                    },
              icon: const Icon(Icons.play_arrow),
              label: Text('Oyunu Başlat  •  ${room.totalRounds} tur'),
            )
          else
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 12),
                  Text('Kurucunun başlatması bekleniyor...'),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PlayerRow extends StatelessWidget {
  final Player player;
  final bool isMe;
  final bool isHost;
  final bool canRemove;
  final VoidCallback onRemove;

  const _PlayerRow({
    required this.player,
    required this.isMe,
    required this.isHost,
    required this.canRemove,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: isMe ? Border.all(color: AppTheme.primary, width: 2) : null,
      ),
      child: Row(
        children: [
          PlayerAvatar(player: player, size: 42),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              player.name + (isMe ? ' (sen)' : ''),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          if (player.isBot)
            _Badge(
              label: 'Bot',
              icon: Icons.smart_toy,
              color: AppTheme.tertiary,
            )
          else if (isHost)
            _Badge(label: 'Kurucu', color: AppTheme.secondary),
          if (canRemove)
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.close, size: 18),
              color: Colors.white54,
              tooltip: 'Botu çıkar',
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color color;
  const _Badge({required this.label, this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Host'a özel ayar paneli: tur sayısı, süre, kategoriler.
class _HostSettings extends StatelessWidget {
  final GameRoom room;
  final RoomService service;

  const _HostSettings({required this.room, required this.service});

  void _save({int? rounds, int? duration, List<String>? cats}) {
    service.updateSettings(
      code: room.code,
      totalRounds: rounds ?? room.totalRounds,
      roundDurationSec: duration ?? room.roundDurationSec,
      enabledCategoryKeys: cats ??
          (room.enabledCategoryKeys.isEmpty
              ? Category.values.map((c) => c.key).toList()
              : room.enabledCategoryKeys),
    );
  }

  List<String> get _enabled => room.enabledCategoryKeys.isEmpty
      ? Category.values.map((c) => c.key).toList()
      : room.enabledCategoryKeys;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.tune, size: 18, color: Colors.white70),
              SizedBox(width: 6),
              Text('Oyun Ayarları',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          _Stepper(
            label: 'Tur sayısı',
            value: '${room.totalRounds}',
            onMinus: room.totalRounds > 1
                ? () => _save(rounds: room.totalRounds - 1)
                : null,
            onPlus: room.totalRounds < 15
                ? () => _save(rounds: room.totalRounds + 1)
                : null,
          ),
          const SizedBox(height: 10),
          _Stepper(
            label: 'Süre (sn)',
            value: '${room.roundDurationSec}',
            onMinus: room.roundDurationSec > 20
                ? () => _save(duration: room.roundDurationSec - 10)
                : null,
            onPlus: room.roundDurationSec < 120
                ? () => _save(duration: room.roundDurationSec + 10)
                : null,
          ),
          const SizedBox(height: 14),
          const Text('Kategoriler', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in Category.values)
                _CategoryToggle(
                  category: c,
                  enabled: _enabled.contains(c.key),
                  onTap: () {
                    final set = _enabled.toList();
                    if (set.contains(c.key)) {
                      if (set.length > 1) set.remove(c.key); // en az 1 kalsın
                    } else {
                      set.add(c.key);
                    }
                    _save(cats: set);
                  },
                ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: const [
              Icon(Icons.smart_toy, size: 18, color: Colors.white70),
              SizedBox(width: 6),
              Text('Botlar', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 8),
          _Stepper(
            label: 'Bot sayısı',
            value: '${room.botCount}',
            onMinus: room.botCount > 0
                ? () => service.setBotCount(room.code, room.botCount - 1)
                : null,
            onPlus: room.players.length < 8
                ? () => service.setBotCount(room.code, room.botCount + 1)
                : null,
          ),
          const SizedBox(height: 12),
          const Text('Zorluk', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final d in const [
                ('kolay', 'Kolay', AppTheme.primary),
                ('orta', 'Orta', AppTheme.secondary),
                ('zor', 'Zor', Color(0xFFE53935)),
              ])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _DifficultyChip(
                      label: d.$2,
                      color: d.$3,
                      selected: room.botDifficulty == d.$1,
                      onTap: () => service.setBotDifficulty(room.code, d.$1),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _DifficultyChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.25) : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.white60,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _Stepper({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        IconButton(
          onPressed: onMinus,
          icon: const Icon(Icons.remove_circle_outline),
          color: AppTheme.tertiary,
        ),
        SizedBox(
          width: 36,
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        IconButton(
          onPressed: onPlus,
          icon: const Icon(Icons.add_circle_outline),
          color: AppTheme.primary,
        ),
      ],
    );
  }
}

class _CategoryToggle extends StatelessWidget {
  final Category category;
  final bool enabled;
  final VoidCallback onTap;

  const _CategoryToggle({
    required this.category,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.categoryColor(category.key);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: enabled
              ? color.withValues(alpha: 0.22)
              : AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: enabled ? color : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(category.emoji, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 5),
            Text(
              category.label,
              style: TextStyle(
                color: enabled ? color : Colors.white38,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              enabled ? Icons.check_circle : Icons.circle_outlined,
              size: 14,
              color: enabled ? color : Colors.white38,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomCodeCard extends StatelessWidget {
  final String code;
  const _RoomCodeCard({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.surfaceLight, AppTheme.surface],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('ODA KODU',
              style: TextStyle(color: Colors.white60, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text(
            code,
            style: const TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.bold,
              letterSpacing: 12,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Kod kopyalandı!')),
                  );
                },
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Kopyala'),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  SharePlus.instance.share(
                    ShareParams(text: DeepLinkService.inviteText(code)),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.tertiary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
                icon: const Icon(Icons.share, size: 18),
                label: const Text('Davet Et'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
