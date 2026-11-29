import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:everyday_todo/app/app.dart';
import 'package:everyday_todo/app/router.dart';
import 'package:everyday_todo/app/wiring.dart';
import 'package:everyday_todo/core/database/app_database.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/core/providers.dart';
import 'package:everyday_todo/core/time/clock.dart';
import 'package:everyday_todo/features/lists/data/drift_list_repository.dart';
import 'package:everyday_todo/features/settings/application/settings_controller.dart';
import 'package:everyday_todo/features/settings/data/drift_settings_repository.dart';
import 'package:everyday_todo/features/settings/domain/app_settings.dart';
import 'package:everyday_todo/features/tags/data/drift_tag_repository.dart';
import 'package:everyday_todo/features/tasks/data/drift_task_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../tool/seeder/demo_seeder.dart';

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

/// An in-memory database with its repositories, for tests that do not need
/// a widget tree and for seeding the ones that do.
class TestData {
  TestData({DateTime? now})
      : clock = FixedClock(now ?? referenceNow),
        database = AppDatabase(DatabaseConnection(
          NativeDatabase.memory(),
          // Without this, drift keeps a timer alive after the last listener
          // leaves, which widget tests report as a leak.
          closeStreamsSynchronously: true,
        ));

  final FixedClock clock;
  final AppDatabase database;
  int _counter = 0;

  String newId() => 'id-${(_counter++).toString().padLeft(5, '0')}';

  late final tasks = DriftTaskRepository(database, clock, newId);
  late final lists = DriftListRepository(database, clock, newId);
  late final tags = DriftTagRepository(database, clock, newId);
  late final settings = DriftSettingsRepository(database, clock);

  late final seeder =
      DemoSeeder(tasks: tasks, lists: lists, tags: tags, clock: clock);

  Future<void> init() => lists.ensureInbox('Inbox');

  Future<void> close() => database.close();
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
    this.seed,
    this.demo = false,
  });

  final AppLanguage language;
  final Brightness brightness;
  final Size size;
  final Map<String, String> settings;
  final List<Override> overrides;
  final String? location;
  final double textScale;

  /// Fills the database before the app starts.
  final Future<void> Function(TestData data)? seed;

  /// Seeds the demo content in [language].
  final bool demo;

  bool get isDesktop => size.width >= 1024;

  String get slug =>
      '${language.code}_${brightness == Brightness.dark ? 'night' : 'day'}_'
      '${isDesktop ? 'desktop' : 'phone'}';

  AppConfig copyWith({String? location}) => AppConfig(
        language: language,
        brightness: brightness,
        size: size,
        settings: settings,
        overrides: overrides,
        location: location ?? this.location,
        textScale: textScale,
        seed: seed,
        demo: demo,
      );
}

/// Disposes a provider container exactly once, from whichever comes first:
/// the widget tree going away or the test's tear-down.
class _ScopeLifetime {
  _ScopeLifetime(this.container);

  final ProviderContainer container;
  bool _disposed = false;

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    container.dispose();
  }
}

class _ScopeOwner extends StatefulWidget {
  const _ScopeOwner({super.key, required this.lifetime, required this.child});

  final _ScopeLifetime lifetime;
  final Widget child;

  @override
  State<_ScopeOwner> createState() => _ScopeOwnerState();
}

class _ScopeOwnerState extends State<_ScopeOwner> {
  @override
  void dispose() {
    // Children are unmounted before their parent, so nothing listens now.
    widget.lifetime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The running app under test: its providers and its data.
class TestApp {
  TestApp(this.container, this.data);

  final ProviderContainer container;
  final TestData data;
}

/// Pumps the real app with a fixed clock, an in-memory database and the
/// given language, theme and window size.
Future<TestApp> pumpApp(
  WidgetTester tester, [
  AppConfig config = const AppConfig(),
]) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = config.size;
  tester.platformDispatcher.textScaleFactorTestValue = config.textScale;

  final settings = <String, String>{
    SettingKeys.language: config.language.code,
    SettingKeys.theme: config.brightness == Brightness.dark ? 'dark' : 'light',
    SettingKeys.onboardingDone: '1',
    ...config.settings,
  };

  final data = TestData();
  // Database work is real asynchronous I/O, which the fake clock of a
  // widget test does not advance.
  await tester.runAsync(() async {
    await data.init();
    for (final MapEntry(:key, :value) in settings.entries) {
      await data.settings.write(key, value);
    }
    if (config.demo) await data.seeder.seedDemo(config.language.code);
    await config.seed?.call(data);
  });

  final container = ProviderContainer(
    overrides: [
      ...repositoryOverrides(
          database: data.database, clock: data.clock, newId: data.newId),
      initialSettingsProvider.overrideWithValue(settings),
      deviceLocaleProvider
          .overrideWith(() => TestDeviceLocale(const Locale('en', 'GB'))),
      deviceUses24HourProvider.overrideWithValue(true),
      inputIdiomProvider.overrideWithValue(
          config.isDesktop ? InputIdiom.pointer : InputIdiom.touch),
      ...config.overrides,
    ],
  );
  final scope = _ScopeLifetime(container);
  // The providers must go before the database does. A passing test disposes
  // them when its widget tree is torn down (which also cancels their timers
  // before the framework checks for leaks); a failing test leaves the tree
  // mounted, so the tear-down does it.
  addTearDown(() async {
    scope.dispose();
    await data.close();
  });
  // Registered after, so they run before: tear-downs go last in, first out,
  // and resetting the view notifies an app that may still be mounted.
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    _ScopeOwner(
      // A fresh owner per pump: a test may start the app more than once.
      key: UniqueKey(),
      lifetime: scope,
      child: UncontrolledProviderScope(
        container: container,
        child: const EverydayApp(),
      ),
    ),
  );
  await settle(tester);

  final location = config.location;
  if (location != null) {
    container.read(routerProvider).go(location);
    await settle(tester);
  }
  return TestApp(container, data);
}

/// Lets database streams deliver and animations finish. Queries complete on
/// real time, so this alternates real waits with frame pumps.
Future<void> settle(WidgetTester tester, {int rounds = 3}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
  }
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
  Map<String, String> settings = const {},
  List<Override> overrides = const [],
  Future<void> Function(TestData data)? seed,
  bool demo = false,
}) =>
    [
      for (final language in AppLanguage.values)
        for (final brightness in Brightness.values.reversed)
          for (final size in [phoneSize, desktopSize])
            AppConfig(
              language: language,
              brightness: brightness,
              size: size,
              settings: settings,
              overrides: overrides,
              seed: seed,
              demo: demo,
            ),
    ];

/// Declares one golden test per variant for the screen at [location].
/// Images land in `test/goldens/<name>/<lang>_<theme>_<size>.png`.
void goldenScreen(
  String name, {
  String? location,
  String? Function(AppConfig config, TestApp app)? locationFor,
  Map<String, String> settings = const {},
  List<Override> overrides = const [],
  Future<void> Function(TestData data)? seed,
  bool demo = false,
  Future<void> Function(WidgetTester tester, AppConfig config, TestApp app)?
      setUp,
}) {
  for (final config in goldenVariants(
      settings: settings, overrides: overrides, seed: seed, demo: demo)) {
    testWidgets('$name ${config.slug}', (tester) async {
      await withPlatform(config, () async {
        debugDisableShadows = false;
        try {
          final app = await pumpApp(tester, config);
          final target = locationFor?.call(config, app) ?? location;
          if (target != null) {
            app.container.read(routerProvider).go(target);
            await settle(tester);
          }
          if (setUp != null) {
            await setUp(tester, config, app);
            await settle(tester);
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
