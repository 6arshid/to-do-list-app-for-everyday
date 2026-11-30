import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/l10n/gen/app_localizations.dart';
import '../features/about/presentation/about_screen.dart';
import '../features/lists/domain/task_list.dart';
import '../features/lists/presentation/list_screen.dart';
import '../features/lists/presentation/lists_hub_screen.dart';
import '../features/lists/presentation/smart_list_screen.dart';
import '../features/reminders/presentation/reminders_help_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/tags/presentation/tag_screen.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/upcoming/presentation/upcoming_screen.dart';
import 'placeholder_screen.dart';
import 'shell/app_shell.dart';
import 'shell/destinations.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.today,
    routes: [
      // Full-screen pages for narrow layouts, above the bottom bar.
      GoRoute(
        path: Routes.settings,
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'about',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const AboutScreen(),
          ),
          GoRoute(
            path: 'reminders',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const RemindersHelpScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
          location: state.uri.path,
        ),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.today,
              builder: (context, state) => const TodayScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.upcoming,
              builder: (context, state) => const UpcomingScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.lists,
              builder: (context, state) => const ListsHubScreen(),
              routes: [
                GoRoute(
                  path: 'list/:id',
                  builder: (context, state) => ListScreen(
                    key: ValueKey('list-${state.pathParameters['id']}'),
                    listId: state.pathParameters['id']!,
                  ),
                ),
                GoRoute(
                  path: 'tag/:id',
                  builder: (context, state) => TagScreen(
                    key: ValueKey('tag-${state.pathParameters['id']}'),
                    tagId: state.pathParameters['id']!,
                  ),
                ),
                GoRoute(
                  path: 'smart/:kind',
                  redirect: (context, state) =>
                      SmartList.parse(state.pathParameters['kind']) == null
                          ? Routes.lists
                          : null,
                  builder: (context, state) => SmartListScreen(
                    key: ValueKey('smart-${state.pathParameters['kind']}'),
                    kind: SmartList.parse(state.pathParameters['kind'])!,
                  ),
                ),
                GoRoute(
                  path: 'calendar',
                  builder: (context, state) => PlaceholderScreen(
                      title: AppLocalizations.of(context).navCalendar),
                ),
                GoRoute(
                  path: 'matrix',
                  builder: (context, state) => PlaceholderScreen(
                      title: AppLocalizations.of(context).navMatrix),
                ),
                GoRoute(
                  path: 'stats',
                  builder: (context, state) => PlaceholderScreen(
                      title: AppLocalizations.of(context).navStatistics),
                ),
                GoRoute(
                  path: 'countdowns',
                  builder: (context, state) => PlaceholderScreen(
                      title: AppLocalizations.of(context).navCountdowns),
                ),
                GoRoute(
                  path: 'settings',
                  builder: (context, state) =>
                      const SettingsScreen(inShell: true),
                  routes: [
                    GoRoute(
                      path: 'about',
                      builder: (context, state) => const AboutScreen(),
                    ),
                    GoRoute(
                      path: 'reminders',
                      builder: (context, state) => const RemindersHelpScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.habits,
              builder: (context, state) => PlaceholderScreen(
                  title: AppLocalizations.of(context).navHabits),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: Routes.focus,
              builder: (context, state) => PlaceholderScreen(
                  title: AppLocalizations.of(context).navFocus),
            ),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
