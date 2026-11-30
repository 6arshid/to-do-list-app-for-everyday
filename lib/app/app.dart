import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design/metrics.dart';
import '../core/design/theme.dart';
import '../core/design/tokens.dart';
import '../core/l10n/fmt.dart';
import '../core/l10n/gen/app_localizations.dart';
import '../core/l10n/locale_profile.dart';
import '../core/providers.dart';
import '../features/reminders/application/reminder_responses.dart';
import '../features/reminders/application/reminder_scheduler.dart';
import '../features/reminders/data/device_zone.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/domain/app_settings.dart';
import 'app_info.dart';
import 'router.dart';

class EverydayApp extends ConsumerStatefulWidget {
  const EverydayApp({super.key});

  @override
  ConsumerState<EverydayApp> createState() => _EverydayAppState();
}

class _EverydayAppState extends ConsumerState<EverydayApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    ref.read(deviceLocaleProvider.notifier).refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(todayProvider.notifier).refresh();
      _replanOnResume();
    }
  }

  /// Extends the reminder window, and follows a change of time zone.
  Future<void> _replanOnResume() async {
    final zone = ref.read(wallClockZoneProvider);
    final scheduler = ref.read(reminderSchedulerProvider);
    if (zone is DeviceZone && await zone.refresh()) {
      await scheduler.resync();
    } else {
      await scheduler.sync();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(reminderBootProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(localeProfileProvider);
    final router = ref.watch(routerProvider);
    final idiom = ref.watch(inputIdiomProvider);

    final persian = profile.language == AppLanguage.fa;
    final compact = idiom == InputIdiom.pointer &&
        settings.density == DensitySetting.compact;
    final accent = Accent.values[settings.accent.index];

    ThemeData theme(Brightness brightness) => buildAppTheme(
          brightness: brightness,
          accent: accent,
          trueBlack: settings.trueBlack,
          persian: persian,
          compact: compact,
        );

    return MaterialApp.router(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: localeOf(profile.language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      themeMode: switch (settings.theme) {
        ThemeSetting.system => ThemeMode.system,
        ThemeSetting.light => ThemeMode.light,
        ThemeSetting.dark => ThemeMode.dark,
      },
      themeAnimationDuration: Motion.enter,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final dark = Theme.of(context).brightness == Brightness.dark;
        final icons = dark ? Brightness.light : Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: icons,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: icons,
            systemNavigationBarContrastEnforced: false,
          ),
          child: MediaQuery(
            data: media.copyWith(
              textScaler:
                  _ScaledTextScaler(media.textScaler, settings.textScale),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}

/// The system text scale multiplied by the in-app scale.
class _ScaledTextScaler extends TextScaler {
  const _ScaledTextScaler(this.base, this.factor);

  final TextScaler base;
  final double factor;

  @override
  double scale(double fontSize) => base.scale(fontSize) * factor;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => base.textScaleFactor * factor;

  @override
  bool operator ==(Object other) =>
      other is _ScaledTextScaler && other.base == base && other.factor == factor;

  @override
  int get hashCode => Object.hash(base, factor);
}
