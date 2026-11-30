import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uuid/uuid.dart';

import '../core/database/open_database.dart';
import '../core/platform/notification_gateway.dart';
import '../core/platform/window_service.dart';
import '../core/platform/windows/desktop_window_service.dart';
import '../core/time/clock.dart';
import '../features/about/presentation/about_screen.dart';
import '../features/lists/data/drift_list_repository.dart';
import '../features/reminders/application/reminder_scheduler.dart';
import '../features/reminders/data/device_zone.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/data/drift_settings_repository.dart';
import '../features/tasks/data/drift_task_repository.dart';
import 'app.dart';
import 'app_info.dart';
import 'notifications_wiring.dart';
import 'wiring.dart';

/// Deleted tasks stay in the Trash this long before they are purged.
const trashRetention = Duration(days: 30);

/// Start-up wiring: the only place that picks platform implementations.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicences();

  final isWindows = defaultTargetPlatform == TargetPlatform.windows;
  const clock = SystemClock();
  const uuid = Uuid();
  String newId() => uuid.v4();

  final packageInfo = await PackageInfo.fromPlatform();

  final database = openAppDatabase();
  final initialSettings =
      await DriftSettingsRepository(database, clock).loadAll();

  // The Inbox always exists. Its stored name is never shown; the interface
  // uses the localised label.
  await DriftListRepository(database, clock, newId).ensureInbox('Inbox');
  // Trash keeps tasks for 30 days; older ones are purged at app start.
  await DriftTaskRepository(database, clock, newId)
      .purgeDeletedBefore(clock.nowUtc().subtract(trashRetention));

  final WindowService windowService =
      isWindows ? DesktopWindowService() : const NoopWindowService();
  await windowService.init(
    title: AppInfo.name,
    minimumSize: const Size(420, 600),
  );

  final zone = await DeviceZone.load();
  final notifications = createNotificationGateway();
  // Not awaited: a slow job scheduler must not hold up the first frame.
  registerDailyReminderJob().ignore();

  if (!isWindows) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  runApp(
    ProviderScope(
      overrides: [
        ...repositoryOverrides(database: database, clock: clock, newId: newId),
        initialSettingsProvider.overrideWithValue(initialSettings),
        windowServiceProvider.overrideWithValue(windowService),
        appVersionProvider.overrideWithValue(packageInfo.version),
        notificationGatewayProvider.overrideWithValue(notifications),
        wallClockZoneProvider.overrideWithValue(zone),
      ],
      child: const EverydayApp(),
    ),
  );
}

void _registerFontLicences() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Schibsted Grotesk'],
      await rootBundle.loadString('assets/fonts/SchibstedGrotesk-OFL.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      const ['Vazirmatn'],
      await rootBundle.loadString('assets/fonts/Vazirmatn-OFL.txt'),
    );
    yield LicenseEntryWithLineBreaks(
      const ['Phosphor Icons'],
      await rootBundle.loadString('assets/fonts/Phosphor-LICENSE.txt'),
    );
  });
}
