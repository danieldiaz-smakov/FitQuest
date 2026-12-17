import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/program.dart';
import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../services/api_client.dart';

class WorkoutScreen extends StatelessWidget {
  const WorkoutScreen({super.key});

  Future<void> _addSet(BuildContext context) async {
    final wp = context.read<WorkoutProvider>();
    final workout = wp.workout;
    if (workout == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChangeNotifierProvider.value(
        value: wp,
        child: const _AddSetSheet(),
      ),
    );
  }

  Future<void> _finish(BuildContext context) async {
    final wp = context.read<WorkoutProvider>();
    try {
      final result = await wp.complete();
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _CompletionDialog(result: result),
      );
      if (context.mounted) context.pop(true);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel workout?'),
        content: const Text('All logged sets will be discarded.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep going')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cancel workout')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<WorkoutProvider>().cancel();
      if (context.mounted) context.pop(false);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final workout = context.watch<WorkoutProvider>().workout;
    if (workout == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: () => _cancel(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _PlanSection(plan: workout.plan, sets: workout.sets),
                const SizedBox(height: 16),
                _SetsSection(workout: workout),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _addSet(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Set'),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => _finish(context),
                  child: const Text('Finish'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanSection extends StatelessWidget {
  final List<PlannedExercise> plan;
  final List<WorkoutSet> sets;
  const _PlanSection({required this.plan, required this.sets});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Plan', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        ...plan.map((e) {
          final done = sets.where((s) => s.exerciseName == e.name).length;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Icon(
                  e.isWeighted ? Icons.fitness_center : Icons.directions_run,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(e.name)),
                Text('$done / ${e.targetSets} sets',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _SetsSection extends StatelessWidget {
  final Workout workout;
  const _SetsSection({required this.workout});

  @override
  Widget build(BuildContext context) {
    if (workout.sets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text('No sets yet',
            style: Theme.of(context).textTheme.bodySmall),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Logged sets', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        ...workout.sets.map((s) => _SetTile(key: ValueKey(s.id), set: s)),
      ],
    );
  }
}

class _SetTile extends StatelessWidget {
  final WorkoutSet set;
  const _SetTile({super.key, required this.set});

  @override
  Widget build(BuildContext context) {
    final subtitle = set.weightKg != null
        ? '${set.reps} reps × ${set.weightKg} kg'
        : '${set.reps} reps';
    return Dismissible(
      key: ValueKey(set.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Theme.of(context).colorScheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) async {
        try {
          await context.read<WorkoutProvider>().removeSet(set.id);
        } on ApiException catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(e.message)));
          }
        }
      },
      child: ListTile(
        title: Text(set.exerciseName),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.drag_handle),
      ),
    );
  }
}

class _CompletionDialog extends StatelessWidget {
  final CompletionResult result;
  const _CompletionDialog({required this.result});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(result.rankedUp ? '🏆 Rank Up!' : 'Workout Complete!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('+${result.earnedXp} XP earned'),
          if (result.rankedUp)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('New rank: ${result.newRankName}'),
            ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Great!'),
        ),
      ],
    );
  }
}

class _AddSetSheet extends StatefulWidget {
  const _AddSetSheet();

  @override
  State<_AddSetSheet> createState() => _AddSetSheetState();
}

class _AddSetSheetState extends State<_AddSetSheet> {
  final _formKey = GlobalKey<FormState>();
  final _repsCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();

  late String _selectedExercise;
  bool _saving = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    final plan = context.read<WorkoutProvider>().workout!.plan;
    _selectedExercise = plan.first.name;
  }

  @override
  void dispose() {
    _repsCtrl.dispose();
    _weightCtrl.dispose();
    super.dispose();
  }

  PlannedExercise? get _currentExercise {
    final plan = context.read<WorkoutProvider>().workout?.plan ?? [];
    try {
      return plan.firstWhere((e) => e.name == _selectedExercise);
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      final ex = _currentExercise;
      await context.read<WorkoutProvider>().addSet(
            _selectedExercise,
            int.parse(_repsCtrl.text.trim()),
            ex != null && ex.isWeighted
                ? double.parse(_weightCtrl.text.trim())
                : null,
          );
      if (mounted) Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.read<WorkoutProvider>().workout?.plan ?? [];
    final isWeighted = _currentExercise?.isWeighted ?? false;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Add Set', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _selectedExercise,
              decoration: const InputDecoration(labelText: 'Exercise'),
              items: plan
                  .map((e) =>
                      DropdownMenuItem(value: e.name, child: Text(e.name)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedExercise = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _repsCtrl,
              keyboardType: TextInputType.number,
              textInputAction:
                  isWeighted ? TextInputAction.next : TextInputAction.done,
              decoration: const InputDecoration(labelText: 'Reps'),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 1 || n > 100) return 'Reps: 1–100';
                return null;
              },
            ),
            if (isWeighted) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _weightCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
                validator: (v) {
                  final n = double.tryParse(v ?? '');
                  if (n == null || n < 0.5 || n > 300) return 'Weight: 0.5–300 kg';
                  return null;
                },
              ),
            ],
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(_error,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
