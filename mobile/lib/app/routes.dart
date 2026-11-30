import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'theme.dart';
import '../core/widgets/glass_widgets.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/register_screen.dart';
import '../features/auth/presentation/verify_otp_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/human_chat/presentation/human_chat_screen.dart';
import '../features/ai_companion/presentation/ai_chat_screen.dart';
import '../features/ai_companion/presentation/memories_screen.dart';
import '../features/ai_companion/presentation/gallery_screen.dart';

/// Bridges Riverpod auth state changes to GoRouter without recreating GoRouter itself.
class _GoRouterRefreshNotifier extends ChangeNotifier {
  _GoRouterRefreshNotifier(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (prev, next) {
      if (prev?.isInitializing != next.isInitializing ||
          prev?.isAuthenticated != next.isAuthenticated) {
        notifyListeners();
      }
    });
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _GoRouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      // Stay on splash while initial token check runs so ProfileScreen never mounts prematurely
      if (authState.isInitializing) {
        return loc == '/splash' ? null : '/splash';
      }

      final isAuth = authState.isAuthenticated;
      final isAuthRoute =
          loc == '/login' || loc == '/register' || loc == '/verify-otp';

      if (loc == '/splash') {
        return isAuth ? '/profile' : '/login';
      }
      if (!isAuth && !isAuthRoute) {
        return '/login';
      }
      if (isAuth && isAuthRoute) {
        return '/profile';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const _GlassySplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return VerifyOtpScreen(
            email: extra?['email']?.toString(),
            maskedEmail: extra?['maskedEmail']?.toString(),
            purpose: extra?['purpose']?.toString(),
          );
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/chat/:friendId',
        builder: (context, state) {
          final friendId = state.pathParameters['friendId']!;
          final friendData = state.extra as Map<String, dynamic>?;
          return HumanChatScreen(friendId: friendId, friendData: friendData);
        },
      ),
      GoRoute(
        path: '/ai-chat',
        builder: (context, state) => const AIChatScreen(),
      ),
      GoRoute(
        path: '/memories',
        builder: (context, state) => const MemoriesScreen(),
      ),
      GoRoute(
        path: '/gallery',
        builder: (context, state) => const GalleryScreen(),
      ),
    ],
  );
});

class _GlassySplashScreen extends StatelessWidget {
  const _GlassySplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Soulm8Theme.deepPlum,
      body: AmbientGlassBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlassContainer(
                borderRadius: 999,
                blurSigma: 20,
                opacity: 0.14,
                tintColor: Soulm8Theme.primaryRose,
                borderColor: Soulm8Theme.softPeach.withOpacity(0.4),
                padding: const EdgeInsets.all(24),
                child: const Text('💖', style: TextStyle(fontSize: 42)),
              ),
              const SizedBox(height: 20),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Soulm8Theme.primaryRose,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
