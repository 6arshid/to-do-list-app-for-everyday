import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';

/// The database file name, without extension.
const databaseName = 'everyday_todo';

/// Opens the app's database in the application support folder, on a
/// background isolate. The connection is shared between isolates so
/// notification actions can change tasks while the app is in the background.
AppDatabase openAppDatabase() => AppDatabase(
      driftDatabase(
        name: databaseName,
        native: const DriftNativeOptions(
          shareAcrossIsolates: true,
          databaseDirectory: getApplicationSupportDirectory,
        ),
      ),
    );
