import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Ses efektleri ve titreşim (haptik) yönetimi.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  bool muted = false;

  // Her ses için ayrı oynatıcı (üst üste çalabilsin).
  final _players = <String, AudioPlayer>{};

  AudioPlayer _player(String name) =>
      _players.putIfAbsent(name, () => AudioPlayer()..setReleaseMode(ReleaseMode.stop));

  Future<void> _play(String file) async {
    if (muted) return;
    try {
      final p = _player(file);
      await p.stop();
      await p.play(AssetSource('sounds/$file.wav'));
    } catch (_) {
      // ses çalınamazsa sessizce geç
    }
  }

  /// Geri sayım tik-tak (son saniyeler).
  void tick() {
    _play('tick');
    HapticFeedback.selectionClick();
  }

  /// Tur başlangıcı.
  void start() {
    _play('start');
    HapticFeedback.mediumImpact();
  }

  /// STOP basıldı / tur bitti.
  void stop() {
    _play('stop');
    HapticFeedback.heavyImpact();
  }

  /// Oyun sonu kazanan fanfarı.
  void win() {
    _play('win');
    HapticFeedback.heavyImpact();
  }

  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
    _players.clear();
  }
}
