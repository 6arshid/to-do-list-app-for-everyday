import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../core/platform/window_service.dart';
import '../core/platform/windows/desktop_window_service.dart';
import '../features/about/presentation/about_screen.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/domain/settings_repository.dart';
import 'app.dart';
import 'app_info.dart';

/// Start-up wiring: the only place that picks platform implementations.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicences();

  final isWindows = defaultTargetPlatform == TargetPlatform.windows;

  final packageInfo = await PackageInfo.fromPlatform();

  final SettingsRepository settingsRepository = MemorySettingsRepository();
  final initialSettings = await settingsRepository.loadAll();

  final WindowService windowService =
      isWindows ? DesktopWindowService() : const NoopWindowService();
  await windowService.init(
    title: AppInfo.name,
    minimumSize: const Size(420, 600),
  );

  if (!isWindows) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settingsRepository),
        initialSettingsProvider.overrideWithValue(initialSettings),
        windowServiceProvider.overrideWithValue(windowService),
        appVersionProvider.overrideWithValue(packageInfo.version),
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
