import 'package:flutter/material.dart';

/// Oyuncuların seçebileceği avatar emojileri ve renkler.
class Avatars {
  static const List<String> emojis = [
    '🐻', '🦊', '🐰', '🐸', '🐼', '🦁',
    '🐯', '🐨', '🐵', '🦄', '🐲', '🦉',
  ];

  /// Oyuncu renk paleti (avatar arka planı / vurgu).
  static const List<Color> colors = [
    Color(0xFFFF9800), // turuncu
    Color(0xFF4CAF50), // yeşil
    Color(0xFF2196F3), // mavi
    Color(0xFF9C27B0), // mor
    Color(0xFF00BCD4), // camgöbeği
    Color(0xFFFFC107), // amber
    Color(0xFFE91E63), // pembe
    Color(0xFF8BC34A), // açık yeşil
  ];

  static String emojiAt(int i) => emojis[i % emojis.length];
  static Color colorAt(int i) => colors[i % colors.length];
}
