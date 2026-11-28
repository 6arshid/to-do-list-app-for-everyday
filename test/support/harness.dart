import 'package:everyday_todo/app/app.dart';
import 'package:everyday_todo/app/router.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/core/providers.dart';
import 'package:everyday_todo/core/time/clock.dart';
import 'package:everyday_todo/features/settings/application/settings_controller.dart';
import 'package:everyday_todo/features/settings/domain/app_settings.dart';
import 'package:everyday_todo/features/settings/domain/settings_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// The moment every reference case in the brief is written against:
/// Saturday 28 November 2026, 10:00 (7 Azar 1405).
final referenceNow = DateTime(2026, 11, 28, 10);

const phoneSize = Size(390, 844);
const desktopSize = Size(1280, 800);

class TestDeviceLocale extends DeviceLocaleNotifier {
  TestDeviceLocale(this.locale);

  final Locale locale;

  @override
  Locale build() => locale;

  @override
  void refresh() {}
}

/// Everything a test can vary about the running app.
class AppConfig {
  const AppConfig({
    this.language = AppLanguage.en,
    this.brightness = Brightness.light,
    this.size = phoneSize,
    this.settings = const {},
    this.overrides = const [],
    this.location,
    this.textScale = 1.0,
  });

  final AppLanguage language;
  final Brightness brightness;
  final Size size;
  final Map<String, String> settings;
  final List<Override> overrides;
  final String? location;
  final double textScale;

  bool get isDesktop => size.width >= 1024;

  String get slug =>
      '${language.code}_${brightness == Brightness.dark ? 'night' : 'day'}_'
      '${isDesktop ? 'desktop' : 'phone'}';
}

/// Pumps the real app with a fixed clock, an in-memory settings store and
/// the given language, theme and window size. Returns the provider container.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, [
  AppConfig config = const AppConfig(),
]) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = config.size;
  tester.platformDispatcher.textScaleFactorTestValue = config.textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  final settings = <String, String>{
    SettingKeys.language: config.language.code,
    SettingKeys.theme: config.brightness == Brightness.dark ? 'dark' : 'light',
    SettingKeys.onboardingDone: '1',
    ...config.settings,
  };

  final container = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(FixedClock(referenceNow)),
      settingsRepositoryProvider
          .overrideWithValue(MemorySettingsRepository(settings)),
      initialSettingsProvider.overrideWithValue(settings),
      deviceLocaleProvider
          .overrideWith(() => TestDeviceLocale(const Locale('en', 'GB'))),
      deviceUses24HourProvider.overrideWithValue(true),
      inputIdiomProvider.overrideWithValue(
          config.isDesktop ? InputIdiom.pointer : InputIdiom.touch),
      ...config.overrides,
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const EverydayApp()),
  );
  await tester.pumpAndSettle();

  final location = config.location;
  if (location != null) {
    container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
  }
  return container;
}

/// Runs [body] with the target platform set to match the layout, so desktop
/// goldens get desktop scrollbars and behaviours. The override must be
/// cleared before the test ends, which is why this wraps the body.
Future<void> withPlatform(AppConfig config, Future<void> Function() body) async {
  debugDefaultTargetPlatformOverride =
      config.isDesktop ? TargetPlatform.windows : TargetPlatform.android;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

/// The twelve variants every golden screen is captured in: three languages,
/// two themes, phone and desktop.
List<AppConfig> goldenVariants({
  String? location,
  Map<String, String> settings = const {},
  List<Override> overrides = const [],
}) =>
    [
      for (final language in AppLanguage.values)
        for (final brightness in Brightness.values.reversed)
          for (final size in [phoneSize, desktopSize])
            AppConfig(
              language: language,
              brightness: brightness,
              size: size,
              location: location,
              settings: settings,
              overrides: overrides,
            ),
    ];

/// Declares one golden test per variant for the screen at [location].
/// Images land in `test/goldens/<name>/<lang>_<theme>_<size>.png`.
void goldenScreen(
  String name, {
  String? location,
  String? Function(AppConfig config)? locationFor,
  Map<String, String> settings = const {},
  List<Override> overrides = const [],
  Future<void> Function(WidgetTester tester, AppConfig config)? setUp,
}) {
  for (final base in goldenVariants(settings: settings, overrides: overrides)) {
    final config = AppConfig(
      language: base.language,
      brightness: base.brightness,
      size: base.size,
      settings: base.settings,
      overrides: base.overrides,
      location: locationFor?.call(base) ?? location,
    );
    testWidgets('$name ${config.slug}', (tester) async {
      await withPlatform(config, () async {
        debugDisableShadows = false;
        try {
          await pumpApp(tester, config);
          if (setUp != null) {
            await setUp(tester, config);
            await tester.pumpAndSettle();
          }
          await expectLater(
            find.byType(EverydayApp),
            matchesGoldenFile('../goldens/$name/${config.slug}.png'),
          );
        } finally {
          debugDisableShadows = true;
        }
      });
    }, tags: const ['golden']);
  }
}
