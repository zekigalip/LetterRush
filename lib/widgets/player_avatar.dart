import 'package:flutter/material.dart';

import '../data/avatars.dart';
import '../models/game_models.dart';

/// Oyuncunun avatar emojisini renkli daire içinde gösterir.
class PlayerAvatar extends StatelessWidget {
  final Player player;
  final double size;

  const PlayerAvatar({super.key, required this.player, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final color = Avatars.colorAt(player.colorIndex);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        Avatars.emojiAt(player.avatarIndex),
        style: TextStyle(fontSize: size * 0.5),
      ),
    );
  }
}
