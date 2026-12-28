import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_controller.dart';
import '../models/game_models.dart';
import '../theme.dart';
import 'lobby_screen.dart';

/// Page 1: pick a mode, create or join a game.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PlayerRole _role = PlayerRole.hider;
  final _nameController = TextEditingController(text: 'Sriram');
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final controller = context.read<GameController>();
    controller.myName = _nameController.text.trim();
    await controller.createGame();
    if (mounted) _goLobby();
  }

  Future<void> _join() async {
    final controller = context.read<GameController>();
    controller.myName = _nameController.text.trim();
    await controller.joinGame(_codeController.text.trim(), _role);
    if (mounted) _goLobby();
  }

  void _goLobby() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const LobbyScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            const Text('HIDE &',
                style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900)),
            const Text('SEEK',
                style: TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  color: AppColors.yellow,
                )),
            const SizedBox(height: 12),
            const Text(
              'One hider. A team of seekers. Questions, photos and curses.',
              style: TextStyle(color: AppColors.grey, fontSize: 16),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Your name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            _ModeCard(
              title: 'HIDER',
              body: 'Hide solo. Watch seekers live, answer photo '
                  'questions, earn points, curse them.',
              selected: _role == PlayerRole.hider,
              onTap: () => setState(() => _role = PlayerRole.hider),
            ),
            const SizedBox(height: 16),
            _ModeCard(
              title: 'SEEKER',
              body: 'Team up with other seekers. Buy questions, get '
                  'photos, close in — blind.',
              selected: _role == PlayerRole.seeker,
              onTap: () => setState(() => _role = PlayerRole.seeker),
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: _create,
              child: const Text('Create a game'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Game code',
                      hintText: 'K7PX-42',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.tonal(
                  onPressed: _join,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(120, 56),
                  ),
                  child: const Text('Join'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.body,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String body;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: selected ? AppColors.yellow : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(body, style: const TextStyle(color: AppColors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
