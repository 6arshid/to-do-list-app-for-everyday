import 'package:flutter/material.dart';

import '../core/design/widgets/app_page.dart';
import '../core/design/widgets/empty_state.dart';

/// Stands in for a screen whose milestone has not landed yet. It carries the
/// real title and navigation so the shell can be exercised end to end.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: title,
      body: const Center(child: BrandGlyph()),
    );
  }
}
