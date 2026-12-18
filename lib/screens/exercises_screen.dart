import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/exercise.dart';
import '../providers/exercises_provider.dart';
import '../widgets/loading_body.dart';

class ExercisesScreen extends StatefulWidget {
  const ExercisesScreen({super.key});

  @override
  State<ExercisesScreen> createState() => _ExercisesScreenState();
}

class _ExercisesScreenState extends State<ExercisesScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<ExercisesProvider>();
      if (p.error != null || p.displayed.isEmpty) p.load();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ExercisesProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercises'),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: Icon(
                  p.showFavoritesOnly ? Icons.favorite : Icons.favorite_border,
                  color: p.showFavoritesOnly
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                onPressed: p.toggleFavoritesFilter,
              ),
              if (p.favoriteCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${p.favoriteCount}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search exercises',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                filled: true,
              ),
              onChanged: context.read<ExercisesProvider>().onSearchChanged,
            ),
          ),
        ),
      ),
      body: LoadingBody(
        isLoading: p.loading,
        error: p.error,
        onRetry: () => context.read<ExercisesProvider>().load(),
        child: p.displayed.isEmpty
            ? const Center(child: Text('No exercises found'))
            : ListView.builder(
                itemCount: p.displayed.length,
                itemBuilder: (_, i) => _ExerciseTile(p.displayed[i]),
              ),
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  final Exercise exercise;
  const _ExerciseTile(this.exercise);

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ExercisesProvider>();
    final isFav = p.isFavorite(exercise.id);
    return ListTile(
      leading: Hero(
        tag: 'exercise-icon-${exercise.id}',
        child: CircleAvatar(
          child: Icon(
            exercise.isWeighted ? Icons.fitness_center : Icons.directions_run,
          ),
        ),
      ),
      title: Text(exercise.name),
      subtitle: Text(exercise.muscleGroup),
      trailing: IconButton(
        icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Theme.of(context).colorScheme.primary : null),
        onPressed: () =>
            context.read<ExercisesProvider>().toggleFavorite(exercise.id),
      ),
      onTap: () => context.push('/exercises/${exercise.id}'),
    );
  }
}
