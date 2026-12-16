import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_colors.dart';
import 'muskl_card.dart';

Future<void> openExercisePreview(
    BuildContext context, Map<String, dynamic> exercise) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _ExercisePreviewSheet(exercise: exercise),
  );
}

class _ExercisePreviewSheet extends StatelessWidget {
  const _ExercisePreviewSheet({required this.exercise});

  final Map<String, dynamic> exercise;

  @override
  Widget build(BuildContext context) {
    final mediaUrl = (exercise['media_url'] ?? '').toString();
    final mediaMime = (exercise['media_mime'] ?? '').toString();
    final isVideo = mediaMime.startsWith('video/');
    final instructions = (exercise['instructions'] ??
            exercise['description'] ??
            exercise['notes'] ??
            '')
        .toString()
        .trim();
    return SafeArea(
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Container(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .88),
          decoration: BoxDecoration(
            color: AppColors.bgDeep,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.surfaceHigh),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(children: [
                  const Expanded(
                    child: Text('DETALLE DEL EJERCICIO',
                        style: TextStyle(
                            color: AppColors.red,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1)),
                  ),
                  IconButton(
                      tooltip: 'Cerrar',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close)),
                ]),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        height: 250,
                        color: AppColors.surface,
                        alignment: Alignment.center,
                        child: mediaUrl.isEmpty
                            ? const Icon(Icons.fitness_center,
                                color: AppColors.red, size: 54)
                            : isVideo
                                ? _LoopingMutedPreview(url: mediaUrl)
                                : Image.network(
                                    mediaUrl,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => Icon(
                                        Icons.broken_image_outlined,
                                        color: AppColors.textMuted,
                                        size: 48),
                                  ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text((exercise['muscle_group'] ?? 'Ejercicio').toString(),
                        style: const TextStyle(
                            color: AppColors.red,
                            fontWeight: FontWeight.w800,
                            fontSize: 12)),
                    const SizedBox(height: 5),
                    Text((exercise['name'] ?? 'Ejercicio').toString(),
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      _ExerciseTag(
                          label: 'Equipo',
                          value: (exercise['equipment'] ?? '—').toString()),
                      _ExerciseTag(
                          label: 'Series',
                          value: (exercise['sets'] ?? '—').toString()),
                      _ExerciseTag(
                          label: 'Repeticiones',
                          value: (exercise['reps'] ?? '—').toString()),
                      _ExerciseTag(
                          label: 'Descanso',
                          value: exercise['rest_seconds'] == null
                              ? '—'
                              : '${exercise['rest_seconds']} s'),
                    ]),
                    const SizedBox(height: 16),
                    const Text('Cómo se hace',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    MusklCard(
                      child: Text(instructions.isEmpty
                          ? 'No hay una descripción disponible para este ejercicio.'
                          : instructions),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: Text('Vista de solo lectura',
                          style: TextStyle(
                              color: AppColors.textMuted, fontSize: 11)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExerciseTag extends StatelessWidget {
  const _ExerciseTag({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceHigh),
        ),
        child: Text('$label: $value',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      );
}

class _LoopingMutedPreview extends StatefulWidget {
  const _LoopingMutedPreview({required this.url});
  final String url;

  @override
  State<_LoopingMutedPreview> createState() => _LoopingMutedPreviewState();
}

class _LoopingMutedPreviewState extends State<_LoopingMutedPreview> {
  late final VideoPlayerController _controller;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller.initialize().then((_) async {
      await _controller.setLooping(true);
      await _controller.setVolume(0);
      await _controller.play();
      if (mounted) setState(() {});
    }).catchError((Object error) {
      if (mounted) setState(() => _error = error);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Icon(Icons.broken_image_outlined,
          color: AppColors.textMuted, size: 48);
    }
    if (!_controller.value.isInitialized) {
      return const CircularProgressIndicator(color: AppColors.red);
    }
    final ratio = _controller.value.aspectRatio;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 250),
        child: AspectRatio(
          aspectRatio: ratio > 0 ? ratio : 16 / 9,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}
