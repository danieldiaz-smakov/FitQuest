import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../models/program.dart';
import '../providers/home_provider.dart';
import '../providers/workout_provider.dart';
import '../services/api_client.dart';
import '../widgets/loading_body.dart';

const _rankIcons = {
  'Rookie': Icons.shield_outlined,
  'Regular': Icons.shield,
  'Gym Rat': Icons.fitness_center,
  'Beast': Icons.local_fire_department,
  'Mr. Olympia': Icons.emoji_events,
};

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeProvider>().load();
    });
  }

  Future<void> _openWorkout() async {
    final home = context.read<HomeProvider>();
    final wp = context.read<WorkoutProvider>();
    try {
      if (home.activeWorkout != null) {
        wp.setWorkout(home.activeWorkout!);
      } else {
        await wp.start();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
      return;
    }
    if (!mounted) return;
    final refreshNeeded = await context.push<bool>('/workout');
    if (refreshNeeded == true && mounted) {
      await context.read<HomeProvider>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<HomeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: LoadingBody(
        isLoading: home.loading,
        error: home.error,
        onRetry: () => context.read<HomeProvider>().load(),
        child: RefreshIndicator(
          onRefresh: () => context.read<HomeProvider>().refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (home.character != null) _CharacterCard(home.character!),
              const SizedBox(height: 16),
              if (home.program != null) _ProgramCard(home.program!),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _openWorkout,
                icon: Icon(home.activeWorkout != null
                    ? Icons.play_arrow
                    : Icons.add),
                label: Text(
                    home.activeWorkout != null ? 'Continue Workout' : 'Start Workout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  final Character character;
  const _CharacterCard(this.character);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final icon = _rankIcons[character.rankName] ?? Icons.shield;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 32, color: colorScheme.primary),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(character.rankName,
                        style: Theme.of(context).textTheme.titleMedium),
                    Text('Level ${character.level}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
                const Spacer(),
                Text('${character.totalXp} XP',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: character.xpProgress),
            const SizedBox(height: 4),
            if (character.xpToNextRank != null)
              Text('${character.xpToNextRank} XP to next rank',
                  style: Theme.of(context).textTheme.bodySmall)
            else
              Text('Max rank',
                  style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  final Program program;
  const _ProgramCard(this.program);

  String _goalLabel(String goal) => switch (goal) {
        'LoseWeight' => 'Lose Weight',
        'BuildMuscle' => 'Build Muscle',
        'GeneralFitness' => 'General Fitness',
        _ => goal,
      };

  @override
  Widget build(BuildContext context) {
    final lr = program.loadReduction;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Today's Program",
                style: Theme.of(context).textTheme.titleMedium),
            Text(_goalLabel(program.goal),
                style: Theme.of(context).textTheme.bodySmall),
            if (lr.applies) ...[
              const SizedBox(height: 8),
              Text(
                'Reduced load: ${lr.reasons.map(lr.reasonText).join(', ')}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.secondary),
              ),
            ],
            const SizedBox(height: 12),
            ...program.exercises.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      e.isWeighted
                          ? Icons.fitness_center
                          : Icons.directions_run,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(e.name)),
                    Text('${e.targetSets}×${e.reps}',
                        style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
