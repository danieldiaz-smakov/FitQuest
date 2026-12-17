import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/workout.dart';
import '../services/api_client.dart';
import '../widgets/loading_body.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Workout>? _workouts;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = context.read<ApiClient>();
      final data = await api.get('/api/workouts') as List;
      if (mounted) {
        setState(() {
          _workouts = data
              .map((e) => Workout.fromJson(e as Map<String, dynamic>))
              .toList();
        });
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: LoadingBody(
        isLoading: _loading,
        error: _error,
        onRetry: _load,
        child: RefreshIndicator(
          onRefresh: _load,
          child: _workouts == null || _workouts!.isEmpty
              ? const Center(child: Text('No workouts yet'))
              : ListView.builder(
                  itemCount: _workouts!.length,
                  itemBuilder: (_, i) => _WorkoutTile(_workouts![i]),
                ),
        ),
      ),
    );
  }
}

class _WorkoutTile extends StatelessWidget {
  final Workout workout;
  const _WorkoutTile(this.workout);

  String _formatDate(String iso) {
    final dt = DateTime.parse(iso).toLocal();
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}.${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted = workout.status == 'Completed';
    return ListTile(
      leading: Icon(
        isCompleted ? Icons.check_circle : Icons.cancel,
        color: isCompleted
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline,
      ),
      title: Text(_formatDate(workout.startedAt)),
      subtitle: Text('${workout.sets.length} sets'),
      trailing: isCompleted
          ? Text('+${workout.earnedXp} XP',
              style: Theme.of(context).textTheme.bodySmall)
          : null,
    );
  }
}
