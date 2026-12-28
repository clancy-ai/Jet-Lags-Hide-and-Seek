import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_controller.dart';
import '../models/game_models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'curse_screens.dart';
import 'map_screen.dart';
import 'questions_screen.dart';

/// In-game shell: Map / Questions / Curses / Team tabs.
/// A fresh curse jumps seekers straight to the Curses tab.
class GameShell extends StatefulWidget {
  const GameShell({super.key});

  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> {
  int _tab = 0;
  DateTime? _lastCurseStart;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final session = controller.session;
    if (session == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final curse = session.activeCurse;
    if (!controller.isHider &&
        curse != null &&
        curse.isActive &&
        curse.startedAt != _lastCurseStart) {
      _lastCurseStart = curse.startedAt;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _tab = 2);
      });
    }

    final pendingForHider =
        controller.isHider && session.pendingQuestion != null;

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: const [
            MapScreen(),
            QuestionsScreen(),
            CursesScreen(),
            _TeamScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingForHider,
              child: const Icon(Icons.help_outline),
            ),
            selectedIcon: const Icon(Icons.help),
            label: 'Questions',
          ),
          const NavigationDestination(
            icon: Icon(Icons.casino_outlined),
            selectedIcon: Icon(Icons.casino),
            label: 'Curses',
          ),
          const NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group),
            label: 'Team',
          ),
        ],
      ),
    );
  }
}

class _TeamScreen extends StatelessWidget {
  const _TeamScreen();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final session = controller.session!;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        ScreenTitle('Team', 'Game ${session.code} · ${session.phase.name}'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Card(
            child: ListTile(
              leading: PlayerAvatar(session.hider),
              title: Text(session.hider.name),
              subtitle: const Text('Hider (solo)'),
              trailing: PointsChip('★ ${session.hiderPoints} pts'),
            ),
          ),
        ),
        for (final seeker in session.seekers)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            child: Card(
              child: ListTile(
                leading: PlayerAvatar(seeker),
                title: Text(seeker.id == controller.myId
                    ? '${seeker.name} (you)'
                    : seeker.name),
                subtitle: Text(seeker.online
                    ? 'Seeker · live location on'
                    : 'Seeker · offline'),
              ),
            ),
          ),
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Seekers sync as one team. Each hider plays separately — '
            'another hider means another game.',
            style: TextStyle(color: AppColors.grey),
          ),
        ),
      ],
    );
  }
}
