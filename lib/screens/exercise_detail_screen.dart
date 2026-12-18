import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/exercises_provider.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final String exerciseId;
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ExercisesProvider>();
    final exercise = p.findById(exerciseId);
    if (exercise == null) {
      return const Scaffold(body: Center(child: Text('Exercise not found')));
    }

    final isFav = p.isFavorite(exerciseId);

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
        actions: [
          IconButton(
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                color: isFav ? Theme.of(context).colorScheme.primary : null),
            onPressed: () =>
                context.read<ExercisesProvider>().toggleFavorite(exerciseId),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Hero(
                tag: 'exercise-icon-$exerciseId',
                child: CircleAvatar(
                  radius: 40,
                  child: Icon(
                    exercise.isWeighted
                        ? Icons.fitness_center
                        : Icons.directions_run,
                    size: 36,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Chip(label: Text(exercise.muscleGroup)),
            ),
            const SizedBox(height: 20),
            _Section(title: 'Description', body: exercise.description),
            const SizedBox(height: 16),
            _Section(title: 'Technique', body: exercise.technique),
            const SizedBox(height: 16),
            _Section(title: 'Common Mistakes', body: exercise.commonMistakes),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 6),
        Text(body, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
