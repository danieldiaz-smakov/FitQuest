import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/exercises_provider.dart';
import 'providers/home_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/workout_provider.dart';
import 'router.dart';
import 'services/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Read saved theme before first frame so there is no light/dark flash.
  final isDark = await ThemeProvider.loadSavedDark();
  final api = ApiClient();
  final auth = AuthProvider(api);
  await auth.init();

  final router = buildRouter(auth);

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider.value(value: ThemeProvider(isDark)),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider(create: (_) => HomeProvider(api)),
        ChangeNotifierProvider(create: (_) => WorkoutProvider(api)),
        ChangeNotifierProvider(create: (_) => ExercisesProvider(api)),
      ],
      child: FitQuestApp(router: router),
    ),
  );
}

class FitQuestApp extends StatelessWidget {
  final GoRouter router;
  const FitQuestApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().mode;
    return MaterialApp.router(
      title: 'FitQuest',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
