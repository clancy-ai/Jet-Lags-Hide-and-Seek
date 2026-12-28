import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../game_controller.dart';
import '../models/game_models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'answer_photo_screen.dart';

/// Page 5 (seekers): ask photo questions. Unlimited — each one pays
/// the hider, which is the incentive to ask fewer.
/// Hiders see incoming questions and past answers here instead.
class QuestionsScreen extends StatelessWidget {
  const QuestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    return controller.isHider
        ? const _HiderQuestions()
        : const _SeekerQuestions();
  }
}

class _SeekerQuestions extends StatelessWidget {
  const _SeekerQuestions();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final session = controller.session!;
    final cursed = session.activeCurse?.isActive ?? false;
    final pending = session.pendingQuestion;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const ScreenTitle(
          'Ask the hider',
          'Photo questions · answers come as photos',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: PointsChip(
              'Unlimited — each question pays the hider',
              color: AppColors.red,
            ),
          ),
        ),
        if (cursed)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'You are cursed. No questions until it lifts.',
              style: TextStyle(color: AppColors.red),
            ),
          ),
        if (pending != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Card(
              child: ListTile(
                leading: const Icon(Icons.hourglass_top,
                    color: AppColors.yellow),
                title: Text('Waiting: ${pending.question.title}'),
                subtitle: const Text('Hider has 10 minutes to answer'),
              ),
            ),
          ),
        for (final question in QuestionCatalog.photo)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
            child: Card(
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.card2,
                  child: Text('?',
                      style: TextStyle(
                        color: AppColors.yellow,
                        fontWeight: FontWeight.w800,
                      )),
                ),
                title: Text(question.title,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(question.prompt),
                trailing: Chip(
                  label: Text('${question.points} pts'),
                  backgroundColor: AppColors.card2,
                  labelStyle: const TextStyle(fontFamily: 'Roboto', color: AppColors.yellow),
                  side: BorderSide.none,
                ),
                onTap: (cursed || pending != null)
                    ? null
                    : () => _confirmAsk(context, question),
              ),
            ),
          ),
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            "Ask freely — every question funds the hider's next curse. "
            'Ask less, curse less.',
            style: TextStyle(color: AppColors.red),
          ),
        ),
        ..._answeredPhotos(session),
      ],
    );
  }

  Future<void> _confirmAsk(
      BuildContext context, PhotoQuestion question) async {
    final controller = context.read<GameController>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(question.title),
        content: Text(
          '${question.prompt}\n\nThe hider earns ${question.points} '
          'for answering.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ask'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.askQuestion(question);
  }
}

class _HiderQuestions extends StatelessWidget {
  const _HiderQuestions();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final session = controller.session!;
    final pending = session.pendingQuestion;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const ScreenTitle(
          'Questions',
          'Answer with a photo to earn points',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: PointsChip('Your points: ${session.hiderPoints}'),
          ),
        ),
        if (pending == null)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'No question right now. The seekers are thinking…',
              style: TextStyle(color: AppColors.grey),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: const BorderSide(color: AppColors.yellow, width: 2),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pending.question.title,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      '${pending.question.prompt} '
                      'In-app camera only.',
                      style: const TextStyle(color: AppColors.grey),
                    ),
                    const SizedBox(height: 16),
                    PointsChip(
                      'You earn ${pending.question.points} pts',
                      color: AppColors.teal,
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              AnswerPhotoScreen(request: pending),
                        ),
                      ),
                      child: const Text('Take photo'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ..._answeredPhotos(session),
      ],
    );
  }
}

List<Widget> _answeredPhotos(GameSession session) {
  final answered = session.questions
      .where((q) => q.status == QuestionStatus.answered)
      .toList()
      .reversed;
  if (answered.isEmpty) return const [];
  return [
    const Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Text('Answered',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
    ),
    for (final q in answered)
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
        child: Card(
          child: ListTile(
            leading: const Icon(Icons.photo, color: AppColors.teal),
            title: Text(q.question.title),
            subtitle: Text('Hider earned ${q.question.points}'),
          ),
        ),
      ),
  ];
}
