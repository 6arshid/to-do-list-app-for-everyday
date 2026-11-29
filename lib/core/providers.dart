import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart' show dateTimeSymbolMap;
import 'package:intl/date_symbols.dart';
import 'package:intl/date_time_patterns.dart' show dateTimePatternMap;

import '../features/settings/application/settings_controller.dart';
import 'l10n/fmt.dart';
import 'l10n/gen/app_localizations.dart';
import 'l10n/locale_profile.dart';
import 'time/clock.dart';
import 'time/day.dart';

/// The app's only clock. Tests and golden images override it.
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Whether the app is driven by touch or by keyboard and mouse. It selects
/// the idiom (floating add button and swipes, or inline add row, hover and
/// shortcuts); layout width selects the number of panes.
enum InputIdiom { touch, pointer }

final inputIdiomProvider = Provider<InputIdiom>((ref) {
  return switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia =>
      InputIdiom.touch,
    _ => InputIdiom.pointer,
  };
});

/// The device's language and region. Refreshed when the system locale changes.
final deviceLocaleProvider =
    NotifierProvider<DeviceLocaleNotifier, Locale>(DeviceLocaleNotifier.new);

class DeviceLocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => PlatformDispatcher.instance.locale;

  void refresh() => state = PlatformDispatcher.instance.locale;
}

/// Whether the device prefers the 24-hour clock: the system switch on
/// Android, otherwise the convention of the device's region.
final deviceUses24HourProvider = Provider<bool>((ref) {
  final locale = ref.watch(deviceLocaleProvider);
  if (PlatformDispatcher.instance.alwaysUse24HourFormat) return true;
  final symbols = dateTimeSymbolMap();
  final country = locale.countryCode;
  final DateSymbols? byRegion =
      country == null ? null : symbols['${locale.languageCode}_$country'];
  final DateSymbols? match = byRegion ?? symbols[locale.languageCode];
  if (match == null) return true;
  return !match.TIMEFORMATS.last.contains('a');
});

/// Whether a numeric date such as `10/15` reads month first: the order the
/// device region writes short dates in (CLDR), used for English only. Danish
/// and Persian fix their own order.
final monthFirstProvider = Provider<bool>((ref) {
  final locale = ref.watch(deviceLocaleProvider);
  final language =
      ref.watch(localeProfileProvider.select((profile) => profile.language));
  if (language != AppLanguage.en) return false;
  final patterns = dateTimePatternMap();
  final country = locale.countryCode;
  final candidates = [
    if (country != null) 'en_$country',
    if (country != null) '${locale.languageCode}_$country',
    locale.languageCode,
    'en',
  ];
  final pattern = candidates
      .map((name) => patterns[name]?['yMd'])
      .firstWhere((p) => p != null, orElse: () => 'd/M/y')!;
  final month = pattern.indexOf('M');
  final day = pattern.indexOf('d');
  return month >= 0 && day >= 0 && month < day;
});

/// Language, calendar, digits, clock and week conventions in effect.
final localeProfileProvider = Provider<LocaleProfile>((ref) {
  final locale = ref.watch(deviceLocaleProvider);
  return LocaleProfile.resolve(
    settings: ref.watch(settingsProvider),
    deviceLanguageCode: locale.languageCode,
    deviceCountryCode: locale.countryCode,
    deviceUses24Hour: ref.watch(deviceUses24HourProvider),
  );
});

/// Localised strings without a `BuildContext`, for controllers and services.
final l10nProvider = Provider<AppLocalizations>((ref) {
  final language =
      ref.watch(localeProfileProvider.select((profile) => profile.language));
  return lookupAppLocalizations(localeOf(language));
});

/// The formatting service every number, date and time goes through.
final fmtProvider = Provider<Fmt>((ref) {
  return Fmt(ref.watch(localeProfileProvider), ref.watch(l10nProvider));
});

/// Minutes after local midnight, refreshed on the minute, so "overdue since
/// 14:30" turns red without anyone touching the screen.
final minutesNowProvider =
    NotifierProvider<MinutesNowNotifier, int>(MinutesNowNotifier.new);

class MinutesNowNotifier extends Notifier<int> {
  Timer? _timer;

  @override
  int build() {
    final clock = ref.watch(clockProvider);
    ref.onDispose(() => _timer?.cancel());
    _schedule(clock);
    return clock.minutesNow();
  }

  void refresh() {
    final clock = ref.read(clockProvider);
    final minutes = clock.minutesNow();
    if (minutes != state) state = minutes;
    _schedule(clock);
  }

  void _schedule(Clock clock) {
    _timer?.cancel();
    final now = clock.now();
    _timer = Timer(
      Duration(seconds: 60 - now.second, milliseconds: 50),
      refresh,
    );
  }
}

/// Today's date. Rolls over at local midnight and when the app resumes.
final todayProvider = NotifierProvider<TodayNotifier, Day>(TodayNotifier.new);

class TodayNotifier extends Notifier<Day> {
  Timer? _timer;

  @override
  Day build() {
    final clock = ref.watch(clockProvider);
    ref.onDispose(() => _timer?.cancel());
    _schedule(clock);
    return clock.today();
  }

  /// Re-reads the clock, for when the app returns from the background or the
  /// system time changes.
  void refresh() {
    final clock = ref.read(clockProvider);
    final today = clock.today();
    if (today != state) state = today;
    _schedule(clock);
  }

  void _schedule(Clock clock) {
    _timer?.cancel();
    final now = clock.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(
      nextMidnight.difference(now) + const Duration(seconds: 1),
      refresh,
    );
  }
}
