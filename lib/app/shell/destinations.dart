import 'package:flutter/widgets.dart';
import '../../core/design/phosphor.dart';

import '../../core/l10n/gen/app_localizations.dart';

/// Route locations. Screens navigate through these, never string literals.
abstract final class Routes {
  static const today = '/today';
  static const upcoming = '/upcoming';
  static const lists = '/lists';
  static const habits = '/habits';
  static const focus = '/focus';

  static const calendar = '/lists/calendar';
  static const matrix = '/lists/matrix';
  static const statistics = '/lists/stats';
  static const countdowns = '/lists/countdowns';
  static const settingsInShell = '/lists/settings';
  static const aboutInShell = '/lists/settings/about';
  static const remindersHelpInShell = '/lists/settings/reminders';

  /// Full-screen variants used on narrow layouts, above the bottom bar.
  static const settings = '/settings';
  static const about = '/settings/about';
  static const remindersHelp = '/settings/reminders';
  static const search = '/search';
  static const onboarding = '/onboarding';

  static const inboxId = 'inbox';
  static const inbox = '/lists/list/$inboxId';

  static String list(String id) => '/lists/list/$id';
  static String tag(String id) => '/lists/tag/$id';
  static String smart(String kind) => '/lists/smart/$kind';
  static String filter(String id) => '/lists/filter/$id';
  static String habit(String id) => '/habits/habit/$id';
}

/// The fixed places in the app. Lists, tags and filters are added to the
/// navigation from data.
enum Destination {
  today(Routes.today),
  upcoming(Routes.upcoming),
  inbox(Routes.inbox),
  calendar(Routes.calendar),
  matrix(Routes.matrix),
  lists(Routes.lists),
  habits(Routes.habits),
  focus(Routes.focus),
  countdowns(Routes.countdowns),
  statistics(Routes.statistics),
  settings(Routes.settingsInShell);

  const Destination(this.location);

  final String location;

  String label(AppLocalizations l10n) => switch (this) {
        today => l10n.navToday,
        upcoming => l10n.navUpcoming,
        inbox => l10n.navInbox,
        calendar => l10n.navCalendar,
        matrix => l10n.navMatrix,
        lists => l10n.navLists,
        habits => l10n.navHabits,
        focus => l10n.navFocus,
        countdowns => l10n.navCountdowns,
        statistics => l10n.navStatistics,
        settings => l10n.settings,
      };

  IconData get icon => switch (this) {
        today => Ph.sunHorizon,
        upcoming => Ph.calendarDots,
        inbox => Ph.tray,
        calendar => Ph.calendarBlank,
        matrix => Ph.gridFour,
        lists => Ph.listChecks,
        habits => Ph.repeat,
        focus => Ph.timer,
        countdowns => Ph.hourglassMedium,
        statistics => Ph.chartBar,
        settings => Ph.gearSix,
      };

  /// The fill variant, for the selected navigation item.
  IconData get selectedIcon => switch (this) {
        today => PhFill.sunHorizon,
        upcoming => PhFill.calendarDots,
        inbox => PhFill.tray,
        calendar => PhFill.calendarBlank,
        matrix => PhFill.gridFour,
        lists => PhFill.listChecks,
        habits => PhFill.repeat,
        focus => PhFill.timer,
        countdowns => PhFill.hourglassMedium,
        statistics => PhFill.chartBar,
        settings => PhFill.gearSix,
      };

  /// The five destinations of the bottom bar and the rail, in branch order.
  static const primary = [today, upcoming, lists, habits, focus];
}

/// Whether [location] is at or under [target].
bool locationIsUnder(String location, String target) =>
    location == target || location.startsWith('$target/');
