import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_controller.dart';
import '../models/game_models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Page 7 (hider): spend earned points on dice rolls.
/// Seekers see the active curse (or a quiet "no curse") here.
class CursesScreen extends StatelessWidget {
  const CursesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    return controller.isHider
        ? const _HiderCurses()
        : const _SeekerCurses();
  }
}

class _HiderCurses extends StatefulWidget {
  const _HiderCurses();

  @override
  State<_HiderCurses> createState() => _HiderCursesState();
}

class _HiderCursesState extends State<_HiderCurses> {
  List<int> _dice = const [4, 6];
  bool _rolling = false;
  final _random = Random();

  Future<void> _roll(int dice) async {
    final controller = context.read<GameController>();
    setState(() => _rolling = true);
    // Brief tumble animation; the service decides the real roll.
    for (var i = 0; i < 8; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 70));
      if (!mounted) return;
      setState(() {
        _dice = List.generate(dice, (_) => _random.nextInt(6) + 1);
      });
    }
    try {
      final active = await controller.rollCurse(dice);
      if (!mounted) return;
      // Show dice that sum to the service's roll for honesty.
      setState(() => _dice = _diceForTotal(dice, active.rollTotal));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Rolled ${active.rollTotal} — ${active.curse.title} '
            'applied to the seeker team.',
          ),
        ),
      );
    } on StateError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _rolling = false);
    }
  }

  List<int> _diceForTotal(int dice, int total) {
    if (dice == 1) return [total];
    final first = (total - 1).clamp(1, 6);
    return [first, total - first];
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<GameController>().session!;
    final points = session.hiderPoints;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const ScreenTitle(
          'Curse the seekers',
          'Spend question points on dice rolls',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: PointsChip('★ Your points: $points'),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final value in _dice)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _Die(value),
              ),
          ],
        ),
        const SizedBox(height: 24),
        _RollCard(
          title: 'Roll 1 die',
          body: '★ ${CurseCatalog.oneDieCost} pts · mild curse '
              '(freeze, silence, detour…)',
          enabled: !_rolling && points >= CurseCatalog.oneDieCost,
          onTap: () => _roll(1),
        ),
        _RollCard(
          title: 'Roll 2 dice',
          body: '★ ${CurseCatalog.twoDiceCost} pts · intense curse '
              '(deep freeze, phone lock, blindfold walk…)',
          highlighted: true,
          enabled: !_rolling && points >= CurseCatalog.twoDiceCost,
          onTap: () => _roll(2),
        ),
        if (session.activeCurse?.isActive ?? false)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Active: ${session.activeCurse!.curse.title} '
              '(rolled ${session.activeCurse!.rollTotal})',
              style: const TextStyle(color: AppColors.red),
            ),
          ),
      ],
    );
  }
}

class _RollCard extends StatelessWidget {
  const _RollCard({
    required this.title,
    required this.body,
    required this.enabled,
    required this.onTap,
    this.highlighted = false,
  });

  final String title;
  final String body;
  final bool enabled;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: highlighted ? AppColors.yellow : Colors.transparent,
            width: 2,
          ),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(20),
          title: Text(title,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          subtitle: Text(body),
          trailing: const Icon(Icons.casino, color: AppColors.yellow),
          onTap: enabled ? onTap : null,
          enabled: enabled,
        ),
      ),
    );
  }
}

class _Die extends StatelessWidget {
  const _Die(this.value);
  final int value;

  @override
  Widget build(BuildContext context) {
    const pips = <int, List<Alignment>>{
      1: [Alignment.center],
      2: [Alignment.topLeft, Alignment.bottomRight],
      3: [Alignment.topLeft, Alignment.center, Alignment.bottomRight],
      4: [
        Alignment.topLeft,
        Alignment.topRight,
        Alignment.bottomLeft,
        Alignment.bottomRight,
      ],
      5: [
        Alignment.topLeft,
        Alignment.topRight,
        Alignment.center,
        Alignment.bottomLeft,
        Alignment.bottomRight,
      ],
      6: [
        Alignment.topLeft,
        Alignment.topRight,
        Alignment.centerLeft,
        Alignment.centerRight,
        Alignment.bottomLeft,
        Alignment.bottomRight,
      ],
    };
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          for (final alignment in pips[value]!)
            Align(
              alignment: alignment,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: AppColors.navy,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SeekerCurses extends StatelessWidget {
  const _SeekerCurses();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<GameController>().session!;
    final active = session.activeCurse;
    if (active == null || !active.isActive) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'No curse right now.\nEvery question you ask funds the next one.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.grey, fontSize: 16),
          ),
        ),
      );
    }
    return CursedView(active: active);
  }
}

/// Page 8 (seekers): full-screen curse card with countdown.
class CursedView extends StatefulWidget {
  const CursedView({super.key, required this.active});
  final ActiveCurse active;

  @override
  State<CursedView> createState() => _CursedViewState();
}

class _CursedViewState extends State<CursedView> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final left = active.remaining;
    final mm = left.inMinutes.toString().padLeft(2, '0');
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      color: AppColors.curseBg,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.casino, size: 64, color: AppColors.red),
          const SizedBox(height: 24),
          const Text("YOU'VE BEEN",
              style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
          const Text('CURSED!',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: AppColors.red,
              )),
          const SizedBox(height: 32),
          Card(
            color: const Color(0xFF3A1A30),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: AppColors.red, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(active.curse.title,
                      style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  Text(
                    active.curse.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFE6C8D7)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            left.isNegative ? '00:00' : '$mm:$ss',
            style: const TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.w900,
              color: AppColors.yellow,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Applied to all seekers · rolled ${active.rollTotal} '
            'on ${active.curse.dice} ${active.curse.dice == 1 ? 'die' : 'dice'}',
            style: const TextStyle(color: AppColors.grey),
          ),
        ],
      ),
    );
  }
}
