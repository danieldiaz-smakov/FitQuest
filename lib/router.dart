import 'package:go_router/go_router.dart';
import 'providers/auth_provider.dart';
import 'screens/main_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/profile_form_screen.dart';
import 'screens/workout_screen.dart';
import 'screens/exercise_detail_screen.dart';

GoRouter buildRouter(AuthProvider auth) => GoRouter(
      refreshListenable: auth,
      redirect: (context, state) {
        final status = auth.status;
        final path = state.uri.path;

        if (status == AuthStatus.loading) return null;

        final isPublic = path == '/login' || path == '/register';

        if (status == AuthStatus.unauthenticated) {
          return isPublic ? null : '/login';
        }
        if (status == AuthStatus.needsProfile) {
          return path == '/profile' ? null : '/profile';
        }
        // authenticated: block login/register, allow everything else (incl. /profile for editing)
        if (isPublic) return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (_, _) => const MainScreen()),
        GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, _) => const RegisterScreen()),
        GoRoute(path: '/profile', builder: (_, _) => const ProfileFormScreen()),
        GoRoute(path: '/workout', builder: (_, _) => const WorkoutScreen()),
        GoRoute(
          path: '/exercises/:id',
          builder: (_, state) =>
              ExerciseDetailScreen(exerciseId: state.pathParameters['id']!),
        ),
      ],
    );
