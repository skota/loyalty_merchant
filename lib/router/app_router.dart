import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/models/reward.dart';
import 'package:loyaltytruck/pages/home/sale.dart';
import 'package:loyaltytruck/pages/rewards/confirm_rewards.dart';
import 'package:loyaltytruck/pages/rewards/rewards_page.dart';
import 'package:loyaltytruck/pages/home/home_page.dart';
import 'package:loyaltytruck/pages/scan/scan_page.dart';
import 'package:loyaltytruck/pages/redemptions/redemptions_page.dart';
import 'package:loyaltytruck/widgets/app_shell.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage<void>(child: HomePage()),
          ),
          GoRoute(
            path: '/home/redemptions',
            pageBuilder: (context, state) =>
                const NoTransitionPage<void>(child: RedemptionsPage()),
          ),
        ],
      ),
      GoRoute(path: '/scan', builder: (context, state) => const ScanPage()),
      GoRoute(
        path: '/sale/:deviceId',
        builder: (context, state) {
          final deviceId = state.pathParameters['deviceId']!;
          return SalePage(deviceId: deviceId);
        },
      ),
      GoRoute(
        path: '/rewards/:deviceId',
        builder: (context, state) {
          final deviceId = state.pathParameters['deviceId']!;
          return RewardsPage(deviceId: deviceId);
        },
      ),
      GoRoute(
        path: '/rewards/:deviceId/confirm/:rewardId',
        builder: (context, state) {
          final deviceId = state.pathParameters['deviceId']!;
          final rewardId = state.pathParameters['rewardId']!;
          final reward = state.extra is Reward ? state.extra as Reward : null;

          return ConfirmRewardsPage(
            deviceId: deviceId,
            rewardId: rewardId,
            reward: reward,
          );
        },
      ),
    ],
  );
}
