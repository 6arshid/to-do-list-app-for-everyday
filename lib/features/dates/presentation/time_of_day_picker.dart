import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';

/// Picks a time of day in the user's clock format. Returns minutes after
/// midnight, or null when dismissed. Typed with a pointer, a dial on touch.
Future<int?> pickTimeOfDay(
    BuildContext context, WidgetRef ref, int initialMinutes) async {
  final profile = ref.read(localeProfileProvider);
  final pointer = ref.read(inputIdiomProvider) == InputIdiom.pointer;
  final picked = await showTimePicker(
    context: context,
    initialTime:
        TimeOfDay(hour: initialMinutes ~/ 60, minute: initialMinutes % 60),
    initialEntryMode:
        pointer ? TimePickerEntryMode.input : TimePickerEntryMode.dial,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(alwaysUse24HourFormat: profile.use24Hour),
      child: child!,
    ),
  );
  return picked == null ? null : picked.hour * 60 + picked.minute;
}
