import 'dart:async';

import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../services/room_service.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';

/// Oyun turu görünümü: harf, geri sayım, üç kategori kutusu ve STOP.
class GameView extends StatefulWidget {
  final GameRoom room;
  final String playerId;
  final RoomService service;

  const GameView({
    super.key,
    required this.room,
    required this.playerId,
    required this.service,
  });

  @override
  State<GameView> createState() => _GameViewState();
}

class _GameViewState extends State<GameView>
    with SingleTickerProviderStateMixin {
  final Map<Category, TextEditingController> _controllers = {
    for (final c in Category.values) c: TextEditingController(),
  };

  Timer? _ticker;
  Timer? _saveDebounce;
  late final AnimationController _pulse;
  int _remaining = 0;
  int _round = 0;
  bool _revealing = false;
  bool _stopping = false;
  int _lastTickSecond = -1;

  @override
  void initState() {
    super.initState();
    _round = widget.room.currentRound;
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _tick();
  }

  @override
  void didUpdateWidget(covariant GameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Yeni tur başladıysa kutuları temizle ve başlangıç sesi çal.
    if (widget.room.currentRound != _round) {
      _round = widget.room.currentRound;
      for (final c in _controllers.values) {
        c.clear();
      }
      _stopping = false;
      _lastTickSecond = -1;
      SoundService.instance.start();
    }
  }

  void _tick() {
    final endsAt = widget.room.roundEndsAt;
    if (endsAt == null) return;
    final secs = endsAt.difference(DateTime.now()).inSeconds;
    final clamped = secs < 0 ? 0 : secs;
    if (clamped != _remaining && mounted) {
      setState(() => _remaining = clamped);
      // Son 5 saniyede tik-tak + nabız.
      if (clamped > 0 && clamped <= 5 && clamped != _lastTickSecond) {
        _lastTickSecond = clamped;
        SoundService.instance.tick();
        _pulse.forward(from: 0).then((_) => _pulse.reverse());
      }
    }
    // Süre bittiyse host puanlamayı tetikler.
    if (clamped == 0 &&
        widget.room.isHost(widget.playerId) &&
        widget.room.status == RoomStatus.playing &&
        !_revealing) {
      _revealing = true;
      SoundService.instance.stop();
      widget.service.endRound(widget.room.code).whenComplete(() {
        _revealing = false;
      });
    }
  }

  PlayerAnswer _currentAnswer({bool submitted = false}) {
    return PlayerAnswer(
      playerId: widget.playerId,
      answers: {
        for (final c in Category.values) c.key: _controllers[c]!.text.trim(),
      },
      submitted: submitted,
    );
  }

  void _onChanged() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 600), _save);
  }

  Future<void> _save({bool submitted = false}) async {
    try {
      await widget.service.submitAnswers(
        code: widget.room.code,
        round: widget.room.currentRound,
        playerId: widget.playerId,
        answer: _currentAnswer(submitted: submitted),
      );
    } catch (_) {
      // canlı kayıt; tek hata göz ardı edilebilir
    }
  }

  Future<void> _stop() async {
    if (_stopping) return;
    setState(() => _stopping = true);
    SoundService.instance.stop();
    _saveDebounce?.cancel();
    await _save(submitted: true);
    await widget.service.callStop(
      code: widget.room.code,
      playerId: widget.playerId,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _saveDebounce?.cancel();
    _pulse.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final isHost = room.isHost(widget.playerId);
    final lowTime = _remaining <= 10;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst bilgi: tur ve süre
          Row(
            children: [
              _Chip(
                icon: Icons.flag,
                label: 'Tur ${room.currentRound}/${room.totalRounds}',
              ),
              const Spacer(),
              ScaleTransition(
                scale: Tween<double>(begin: 1.0, end: 1.18).animate(
                  CurvedAnimation(parent: _pulse, curve: Curves.easeOut),
                ),
                child: _TimerBadge(remaining: _remaining, low: lowTime),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Büyük harf
          Center(
            child: Container(
              width: 110,
              height: 110,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.tertiary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.tertiary.withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Text(
                room.currentLetter,
                style: const TextStyle(
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Bu harfle başlayan kelimeler bul!',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          const SizedBox(height: 20),
          // Kategori kutuları
          Expanded(
            child: ListView(
              children: [
                for (final c in room.categories) ...[
                  _CategoryField(
                    category: c,
                    color: AppTheme.categoryColor(c.key),
                    controller: _controllers[c]!,
                    onChanged: (_) => _onChanged(),
                  ),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
          // STOP butonu
          SizedBox(
            height: 60,
            child: ElevatedButton(
              onPressed: _stopping ? null : _stop,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53935),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: _stopping
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'STOP!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
            ),
          ),
          if (!isHost)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Süre dolunca veya biri STOP deyince tur biter.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  final Category category;
  final Color color;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _CategoryField({
    required this.category,
    required this.color,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
            ),
            child: Text(category.emoji, style: const TextStyle(fontSize: 26)),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: category.label,
                filled: false,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.white70),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _TimerBadge extends StatelessWidget {
  final int remaining;
  final bool low;
  const _TimerBadge({required this.remaining, required this.low});

  @override
  Widget build(BuildContext context) {
    final color = low ? const Color(0xFFE53935) : AppTheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.timer, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            '$remaining sn',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
