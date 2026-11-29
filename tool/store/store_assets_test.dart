// Renders the store screenshots and graphics into store/.
//
//   flutter test --update-goldens "tool/store/store_assets_test.dart"
//
// The app runs exactly as in the golden tests (demo data, fixed clock on
// Saturday 28 November 2026), at store resolutions:
//   Android phone  1080 x 1920  (432 x 768 logical at 2.5x)
//   Windows        1920 x 1080  (1280 x 720 logical at 1.5x)
// Without --update-goldens it compares against the files already there.
import 'dart:math' as math;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:everyday_todo/app/app.dart';
import 'package:everyday_todo/app/router.dart';
import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/features/tasks/application/task_ui_state.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test/golden/dates_golden_test.dart' show sentenceFor;
import '../../test/golden/tasks_golden_test.dart' show homeListId, workListId;
import '../../test/support/fonts.dart';
import '../../test/support/harness.dart';

typedef Step = Future<void> Function(
  WidgetTester tester,
  AppConfig config,
  TestApp app,
);

class Shot {
  const Shot(this.name, this.step, {this.dark = false});

  final String name;
  final Step step;
  final bool dark;
}

Step go(String location) => (tester, config, app) async {
  app.container.read(routerProvider).go(location);
};

Future<String> parcelId(WidgetTester tester, TestApp app, String homeId) async {
  late String id;
  await tester.runAsync(() async {
    final tasks = await app.data.tasks.find(TaskQuery(listId: homeId));
    id = tasks.firstWhere((t) => t.task.notes.isNotEmpty).id;
  });
  return id;
}

Future<void> quickAdd(
  WidgetTester tester,
  AppConfig config,
  TestApp app,
) async {
  app.container.read(routerProvider).go(Routes.today);
  await settle(tester);
  if (config.isDesktop) {
    await tester.tap(find.byKey(const ValueKey('quick-add-field')));
  } else {
    await tester.tap(find.byType(FloatingActionButton));
  }
  await settle(tester);
  await tester.enterText(
    find.byKey(const ValueKey('quick-add-field')),
    sentenceFor(config.language),
  );
}

Future<void> taskDetail(
  WidgetTester tester,
  AppConfig config,
  TestApp app,
) async {
  final homeId = await homeListId(tester, app);
  final id = await parcelId(tester, app, homeId);
  app.container.read(routerProvider).go(Routes.list(homeId));
  await settle(tester);
  app.container.read(openTaskProvider.notifier).open(id);
}

Future<void> datePicker(
  WidgetTester tester,
  AppConfig config,
  TestApp app,
) async {
  await taskDetail(tester, config, app);
  await settle(tester);
  await tester.tap(find.byKey(const ValueKey('detail-date')));
}

Future<void> homeList(
  WidgetTester tester,
  AppConfig config,
  TestApp app,
) async {
  final id = await homeListId(tester, app);
  app.container.read(routerProvider).go(Routes.list(id));
}

Future<void> workList(
  WidgetTester tester,
  AppConfig config,
  TestApp app,
) async {
  final id = await workListId(tester, app);
  app.container.read(routerProvider).go(Routes.list(id));
}

final phoneShots = [
  Shot('01_today', go(Routes.today)),
  const Shot('02_quick_add', quickAdd),
  Shot('03_upcoming', go(Routes.upcoming)),
  const Shot('04_subtasks', homeList),
  const Shot('05_task_detail', taskDetail),
  const Shot('06_date_picker', datePicker),
  Shot('07_lists', go(Routes.lists)),
  Shot('08_dark_theme', go(Routes.today), dark: true),
];

final desktopShots = [
  Shot('01_today', go(Routes.today)),
  const Shot('02_quick_add', quickAdd),
  Shot('03_upcoming', go(Routes.upcoming)),
  const Shot('04_task_detail', taskDetail),
  const Shot('05_date_picker', datePicker),
  const Shot('06_sections', workList),
  Shot('07_dark_theme', go(Routes.today), dark: true),
  Shot('08_settings', go(Routes.settingsInShell)),
];

void screenshots({
  required String platform,
  required Size logical,
  required double ratio,
  required List<Shot> shots,
}) {
  for (final language in [AppLanguage.en, AppLanguage.fa]) {
    for (final shot in shots) {
      testWidgets('$platform ${language.code} ${shot.name}', (tester) async {
        final config = AppConfig(
          language: language,
          brightness: shot.dark ? Brightness.dark : Brightness.light,
          size: logical,
          demo: true,
        );
        await withPlatform(config, () async {
          debugDisableShadows = false;
          try {
            final app = await pumpApp(tester, config);
            tester.view.devicePixelRatio = ratio;
            tester.view.physicalSize = logical * ratio;
            await settle(tester);
            await shot.step(tester, config, app);
            await settle(tester);
            await expectLater(
              find.byType(EverydayApp),
              matchesGoldenFile(
                '../../store/screenshots/$platform/${language.code}/${shot.name}.png',
              ),
            );
          } finally {
            debugDisableShadows = true;
          }
        });
      });
    }
  }
}

// ---------------------------------------------------------------------------
// Graphics

const _tileTop = Color(0xFF14A79E);
const _tileBottom = Color(0xFF06726E);
const _saffron = Color(0xFFFFB81F);

/// The app icon from assets/branding/app_icon.svg, drawn at any size.
class LogoPainter extends CustomPainter {
  const LogoPainter({this.radius = 232});

  /// Corner radius in the 1024 design units; 0 for a full-bleed square.
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1024;
    canvas.scale(s);
    const rect = Rect.fromLTWH(0, 0, 1024, 1024);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_tileTop, _tileBottom],
        ).createShader(rect),
    );
    canvas.drawPath(
      Path()
        ..moveTo(250, 552)
        ..lineTo(414, 710)
        ..lineTo(668, 424),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 104
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(const Offset(770, 308), 68, Paint()..color = _saffron);
  }

  @override
  bool shouldRepaint(LogoPainter oldDelegate) => oldDelegate.radius != radius;
}

Widget logo(double size, {double radius = 232}) => SizedBox.square(
  dimension: size,
  child: CustomPaint(painter: LogoPainter(radius: radius)),
);

// Darker than the icon tile, so the tile stands out against it.
const _bgGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0A4F4E), Color(0xFF0C161B)],
);

TextStyle _latin(
  double size,
  FontWeight weight, [
  Color color = Colors.white,
]) => TextStyle(
  fontFamily: 'SchibstedGrotesk',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.15,
);

TextStyle _persian(
  double size,
  FontWeight weight, [
  Color color = Colors.white,
]) => TextStyle(
  fontFamily: 'Vazirmatn',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.6,
);

final _soft = Colors.white.withValues(alpha: 0.86);

/// The icon with the soft shadow of a floating layer.
Widget shadowedLogo(double size) => DecoratedBox(
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(size * 232 / 1024),
    boxShadow: const [
      BoxShadow(
        color: Color(0x66000000),
        blurRadius: 48,
        offset: Offset(0, 16),
      ),
    ],
  ),
  child: logo(size),
);

/// The Day Arc motif: a flat arc with the saffron sun on it.
class ArcPainter extends CustomPainter {
  const ArcPainter({this.progress = 0.62, this.mirror = false});

  final double progress;
  final bool mirror;

  @override
  void paint(Canvas canvas, Size size) {
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final rect = Rect.fromLTWH(0, 0, size.width, size.height * 2);
    Paint line(double alpha) => Paint()
      ..color = Colors.white.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, line(0.18));
    canvas.drawArc(rect, math.pi, math.pi * progress, false, line(0.7));
    final angle = math.pi + math.pi * progress;
    final centre =
        rect.center +
        Offset(
          rect.width / 2 * math.cos(angle),
          rect.height / 2 * math.sin(angle),
        );
    canvas.drawCircle(centre, 13, Paint()..color = _saffron);
  }

  @override
  bool shouldRepaint(ArcPainter oldDelegate) => false;
}

Widget _arc({
  required double left,
  required double right,
  required double top,
  required double height,
  double progress = 0.62,
  bool mirror = false,
}) => Positioned(
  left: left,
  right: right,
  top: top,
  height: height,
  child: CustomPaint(
    painter: ArcPainter(progress: progress, mirror: mirror),
  ),
);

Widget featureGraphic(AppLanguage language) {
  final fa = language == AppLanguage.fa;
  final tagline = fa
      ? 'هر روز، یک روز.\nفهرست کارهای خصوصی و آفلاین، با تقویم جلالی'
      : 'One day at a time.\nA private, offline to-do list.';
  return Directionality(
    textDirection: fa ? TextDirection.rtl : TextDirection.ltr,
    child: Container(
      width: 1024,
      height: 500,
      decoration: const BoxDecoration(gradient: _bgGradient),
      child: Stack(
        children: [
          _arc(left: -80, right: -80, top: 360, height: 150, mirror: fa),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(80, 0, 64, 40),
              child: Row(
                children: [
                  shadowedLogo(210),
                  const SizedBox(width: 56),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'To Do List App\nfor Everyday',
                          textDirection: TextDirection.ltr,
                          textAlign: fa ? TextAlign.right : TextAlign.left,
                          style: _latin(60, FontWeight.w700),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          tagline,
                          style: fa
                              ? _persian(25, FontWeight.w500, _soft)
                              : _latin(28, FontWeight.w500, _soft),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget boxArt() => Directionality(
  textDirection: TextDirection.ltr,
  child: Container(
    width: 1080,
    height: 1080,
    decoration: const BoxDecoration(gradient: _bgGradient),
    child: Stack(
      alignment: Alignment.center,
      children: [
        _arc(left: 90, right: 90, top: 760, height: 200, progress: 0.5),
        Positioned(top: 270, child: shadowedLogo(460)),
      ],
    ),
  ),
);

Widget posterArt() => Directionality(
  textDirection: TextDirection.ltr,
  child: Container(
    width: 720,
    height: 1080,
    decoration: const BoxDecoration(gradient: _bgGradient),
    child: Stack(
      alignment: Alignment.center,
      children: [
        Positioned(top: 200, child: shadowedLogo(300)),
        Positioned(
          top: 590,
          left: 40,
          right: 40,
          child: Text(
            'To Do List App\nfor Everyday',
            textAlign: TextAlign.center,
            style: _latin(64, FontWeight.w700),
          ),
        ),
        Positioned(
          top: 780,
          child: Text(
            'One day at a time.',
            style: _latin(34, FontWeight.w500, _soft),
          ),
        ),
        _arc(left: 60, right: 60, top: 900, height: 140, progress: 0.5),
      ],
    ),
  ),
);

void graphic(String name, Size size, Widget Function() build) {
  testWidgets('graphic $name', (tester) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('graphic'),
        child: Align(alignment: Alignment.topLeft, child: build()),
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('graphic')),
      matchesGoldenFile('../../store/$name.png'),
    );
  });
}

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await loadAppFonts();
  });

  screenshots(
    platform: 'android',
    logical: const Size(432, 768),
    ratio: 2.5,
    shots: phoneShots,
  );
  screenshots(
    platform: 'windows',
    logical: const Size(1280, 720),
    ratio: 1.5,
    shots: desktopShots,
  );

  graphic(
    'graphics/google_play_feature_graphic_1024x500_en',
    const Size(1024, 500),
    () => featureGraphic(AppLanguage.en),
  );
  graphic(
    'graphics/google_play_feature_graphic_1024x500_fa',
    const Size(1024, 500),
    () => featureGraphic(AppLanguage.fa),
  );
  graphic(
    'graphics/microsoft_store_box_art_1080x1080',
    const Size(1080, 1080),
    boxArt,
  );
  graphic(
    'graphics/microsoft_store_poster_art_720x1080',
    const Size(720, 1080),
    posterArt,
  );
  graphic(
    'icons/google_play_icon_512x512',
    const Size(512, 512),
    () => logo(512, radius: 0),
  );
}
