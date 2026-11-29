import 'package:everyday_todo/app/shell/destinations.dart';

import '../support/harness.dart';

void main() {
  goldenScreen(
    'settings',
    locationFor: (config, app) =>
        config.isDesktop ? Routes.settingsInShell : Routes.settings,
  );

  goldenScreen(
    'about',
    locationFor: (config, app) =>
        config.isDesktop ? Routes.aboutInShell : Routes.about,
  );
}
