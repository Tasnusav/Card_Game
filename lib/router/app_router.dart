import 'package:go_router/go_router.dart';

import '../screens/home_screen.dart';
import '../marriage/marriage_game_page.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const marriage = '/marriage';

  static const homeName = 'home';
  static const marriageName = 'marriage';
}

final appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    GoRoute(
      path: AppRoutes.home,
      name: AppRoutes.homeName,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.marriage,
      name: AppRoutes.marriageName,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final playerCount = extra?['playerCount'] as int? ?? 4;
        final playerName = extra?['playerName'] as String? ?? 'You';
        return MarriageGamePage(
          playerCount: playerCount,
          playerName: playerName,
        );
      },
    ),
  ],
);
