import 'package:flutter/material.dart';

import '../models/game_models.dart';
import '../theme.dart';

class PointsChip extends StatelessWidget {
  const PointsChip(this.label, {super.key, this.color = AppColors.yellow});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: color,
      labelStyle: const TextStyle(
        fontFamily: 'Roboto',
        color: AppColors.navy,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide.none,
    );
  }
}

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar(this.player, {super.key, this.radius = 22});
  final Player player;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isHider = player.role == PlayerRole.hider;
    return CircleAvatar(
      radius: radius,
      backgroundColor: isHider ? AppColors.teal : AppColors.red,
      child: Text(
        player.name.isEmpty ? '?' : player.name[0].toUpperCase(),
        style: TextStyle(
          color: isHider ? AppColors.navy : Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: radius * 0.85,
        ),
      ),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, this.subtitle, {super.key});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: AppColors.grey)),
        ],
      ),
    );
  }
}
