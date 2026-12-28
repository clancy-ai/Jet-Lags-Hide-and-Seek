import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_controller.dart';
import '../models/game_models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'game_shell.dart';

/// Page 2: lobby. Hider solo, seeker team synced.
class LobbyScreen extends StatelessWidget {
  const LobbyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final session = controller.session;
    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Game lobby')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Share the code — seekers sync as one team',
              style: TextStyle(color: AppColors.grey)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                children: [
                  const Text('GAME CODE',
                      style: TextStyle(color: AppColors.grey)),
                  Text(
                    session.code,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: AppColors.yellow,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Hider (solo)',
              style: TextStyle(color: AppColors.grey, fontSize: 16)),
          const SizedBox(height: 8),
          _PlayerTile(session.hider, subtitle: 'Hiding zone: 2 km radius'),
          const SizedBox(height: 24),
          const Text('Seeker team (synced)',
              style: TextStyle(color: AppColors.grey, fontSize: 16)),
          const SizedBox(height: 8),
          for (final seeker in session.seekers)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PlayerTile(
                seeker,
                subtitle: seeker.ready ? 'Live location on' : 'Joining…',
              ),
            ),
          const Text(
            'Each hider plays separately — add another hider and '
            'they get their own game.',
            style: TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: () async {
              await controller.startGame();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const GameShell()),
                );
              }
            },
            child: Text(controller.isHider ? 'Start hiding  →' : 'Start seeking  →'),
          ),
        ],
      ),
    );
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile(this.player, {required this.subtitle});
  final Player player;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: PlayerAvatar(player),
        title: Text(player.name,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: player.ready
            ? const PointsChip('READY', color: AppColors.teal)
            : null,
      ),
    );
  }
}
