import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../game_controller.dart';
import '../models/game_models.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Page 6 (hider): answer a question with an in-app camera photo.
/// Gallery picks are deliberately not offered — the photo must be
/// taken now, in the app.
class AnswerPhotoScreen extends StatefulWidget {
  const AnswerPhotoScreen({super.key, required this.request});
  final QuestionRequest request;

  @override
  State<AnswerPhotoScreen> createState() => _AnswerPhotoScreenState();
}

class _AnswerPhotoScreenState extends State<AnswerPhotoScreen> {
  String? _photoPath;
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

  String get _countdown {
    final left = widget.request.deadline.difference(DateTime.now());
    if (left.isNegative) return 'Expired';
    final m = left.inMinutes.toString().padLeft(2, '0');
    final s = (left.inSeconds % 60).toString().padLeft(2, '0');
    return 'Answer within $m:$s';
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final shot = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );
    if (shot != null) setState(() => _photoPath = shot.path);
  }

  Future<void> _send() async {
    if (_photoPath == null) return;
    await context
        .read<GameController>()
        .answerQuestion(widget.request.id, _photoPath!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.request.question;
    return Scaffold(
      appBar: AppBar(title: const Text('Incoming question')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('From the seeker team · answer with a photo',
              style: TextStyle(color: AppColors.grey)),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: AppColors.yellow, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(question.title,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Text(
                    '${question.prompt} In-app camera only.',
                    style: const TextStyle(color: AppColors.grey),
                  ),
                  const SizedBox(height: 16),
                  PointsChip('You earn ★ ${question.points} pts',
                      color: AppColors.teal),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: _photoPath == null
                  ? Container(
                      color: AppColors.card2,
                      child: const Center(
                        child: Icon(Icons.photo_camera,
                            size: 56, color: AppColors.grey),
                      ),
                    )
                  : Image.file(File(_photoPath!), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(_countdown,
                style: const TextStyle(
                    color: AppColors.red, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: 20),
          if (_photoPath == null)
            FilledButton(
              onPressed: _takePhoto,
              child: const Text('Open camera'),
            )
          else ...[
            FilledButton(
              onPressed: _send,
              child: Text('Send photo  ·  +★${question.points}'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _takePhoto,
              child: const Text('Retake'),
            ),
          ],
        ],
      ),
    );
  }
}
