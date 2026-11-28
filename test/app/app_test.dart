import 'package:everyday_todo/app/shell/destinations.dart';
import 'package:everyday_todo/core/l10n/locale_profile.dart';
import 'package:everyday_todo/features/settings/application/settings_controller.dart';
import 'package:everyday_todo/features/settings/domain/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  testWidgets('starts on Today with the bottom bar on a phone', (tester) async {
    await pumpApp(tester);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
  });

  testWidgets('uses the sidebar on a wide window', (tester) async {
    await pumpApp(tester, const AppConfig(size: desktopSize));
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Inbox'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('uses the rail between 600 and 1023', (tester) async {
    await pumpApp(tester, const AppConfig(size: Size(800, 900)));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('language, direction and theme switch live', (tester) async {
    final container = await pumpApp(
        tester, const AppConfig(location: Routes.settings));
    final controller = container.read(settingsProvider.notifier);

    BuildContext context() => tester.element(find.byType(Scaffold).last);

    expect(find.text('Settings'), findsWidgets);
    expect(Directionality.of(context()), TextDirection.ltr);
    expect(Theme.of(context()).brightness, Brightness.light);

    await controller.setEnum(SettingKeys.language, LanguageSetting.fa);
    await tester.pumpAndSettle();
    expect(find.text('تنظیمات'), findsWidgets);
    expect(find.text('Settings'), findsNothing);
    expect(Directionality.of(context()), TextDirection.rtl);

    await controller.setEnum(SettingKeys.language, LanguageSetting.da);
    await tester.pumpAndSettle();
    expect(find.text('Indstillinger'), findsWidgets);
    expect(Directionality.of(context()), TextDirection.ltr);

    await controller.setEnum(SettingKeys.theme, ThemeSetting.dark);
    await tester.pumpAndSettle();
    expect(Theme.of(context()).brightness, Brightness.dark);
  });

  for (final language in AppLanguage.values) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets(
          'settings and about do not overflow in ${language.code} at ${scale}x',
          (tester) async {
        for (final location in [Routes.settings, Routes.about]) {
          await pumpApp(
            tester,
            AppConfig(language: language, location: location, textScale: scale),
          );
          expect(tester.takeException(), isNull, reason: location);
        }
      });
    }
  }
}
