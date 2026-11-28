import 'package:flutter/widgets.dart';

/// The app's icon widget. Icons come from [Ph] and [PhFill] in
/// `phosphor.dart`; the ones that imply a direction (back, chevrons, indent,
/// send) mirror in right-to-left layouts on their own, the rest never do.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final IconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color,
      semanticLabel: semanticLabel,
    );
  }
}
