import 'package:flutter/material.dart';

import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/phosphor.dart';
import '../../../core/design/typography.dart';
import '../../../core/design/widgets/app_icon.dart';

/// A titled group of settings rows.
class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gutter = LayoutSize.of(context).gutter;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
                gutter, Space.x6, gutter, Space.x2),
            child: Text(
              title,
              style: context.type.label.copyWith(color: context.colors.primary),
            ),
          ),
        ),
        ...children,
      ],
    );
  }
}

/// The shared row layout: title, optional subtitle, a trailing control.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.below,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// A full-width control under the title (a slider, a swatch row).
  final Widget? below;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gutter = LayoutSize.of(context).gutter;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
            horizontal: gutter, vertical: Space.x2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: context.type.body),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(top: 2),
                          child: Text(
                            subtitle!,
                            style: context.type.bodyS
                                .copyWith(color: colors.inkMuted),
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: Space.x3),
                  trailing!,
                ],
              ],
            ),
            if (below != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: Space.x2),
                child: below,
              ),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}

class SettingsSwitch extends StatelessWidget {
  const SettingsSwitch({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: SettingsRow(
        title: title,
        subtitle: subtitle,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        trailing: Switch(value: value, onChanged: onChanged),
      ),
    );
  }
}

/// One option of a [SettingsChoice].
class ChoiceOption<T> {
  const ChoiceOption(this.value, this.label);

  final T value;
  final String label;
}

/// A row that shows the current value and opens a menu of options.
class SettingsChoice<T> extends StatelessWidget {
  const SettingsChoice({
    super.key,
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final T value;
  final List<ChoiceOption<T>> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final current = options.firstWhere(
      (option) => option.value == value,
      orElse: () => options.first,
    );
    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        for (final option in options)
          MenuItemButton(
            onPressed: () => onChanged(option.value),
            leadingIcon: SizedBox(
              width: 18,
              child: option.value == value
                  ? AppIcon(Ph.check,
                      size: 18, color: colors.primary)
                  : null,
            ),
            child: Text(option.label),
          ),
      ],
      builder: (context, controller, child) => Semantics(
        button: true,
        value: current.label,
        child: SettingsRow(
          title: title,
          subtitle: subtitle,
          onTap: () => controller.isOpen ? controller.close() : controller.open(),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Text(
                  current.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.body.copyWith(color: colors.inkMuted),
                ),
              ),
              const SizedBox(width: Space.x1),
              AppIcon(Ph.caretUpDown,
                  size: 16, color: colors.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row that leads to another screen.
class SettingsLink extends StatelessWidget {
  const SettingsLink({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.value,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      child: SettingsRow(
        title: title,
        subtitle: subtitle,
        onTap: onTap,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: Space.x1),
                child: Text(value!,
                    style: context.type.body.copyWith(color: colors.inkMuted)),
              ),
            AppIcon(Ph.caretRight,
                size: 16, color: colors.inkFaint),
          ],
        ),
      ),
    );
  }
}

/// A rounded-square colour swatch, used for accents and list colours.
class ColorSwatchTile extends StatelessWidget {
  const ColorSwatchTile({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    this.checkColor,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? checkColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: AnimatedContainer(
              duration: Motion.of(context, Motion.fast),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: const BorderRadius.all(Radius.circular(10)),
                border: Border.all(
                  color: selected ? colors.ink : Colors.transparent,
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              ),
              child: selected
                  ? AppIcon(Ph.check,
                      size: 18, color: checkColor ?? colors.surface)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
