import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'metrics.dart';
import 'tokens.dart';
import 'typography.dart';

/// Builds the Material 3 theme from the tokens. Elevation is expressed with
/// `surface` against `bg` and a hairline; only floating layers cast a shadow.
ThemeData buildAppTheme({
  required Brightness brightness,
  Accent accent = Accent.firoozeh,
  bool trueBlack = false,
  bool persian = false,
  bool compact = false,
  AccentTones? dynamicAccent,
}) {
  final dark = brightness == Brightness.dark;
  final palette =
      dark ? (trueBlack ? Palette.trueBlack : Palette.night) : Palette.day;
  final tones = dynamicAccent ?? accent.tones(brightness);
  final colors =
      AppColors(brightness: brightness, palette: palette, accent: tones);
  final type =
      AppType.build(persian: persian, compact: compact, ink: palette.ink);

  final scheme = ColorScheme(
    brightness: brightness,
    primary: tones.primary,
    onPrimary: tones.onPrimary,
    primaryContainer: tones.container,
    onPrimaryContainer: tones.onContainer,
    secondary: tones.primary,
    onSecondary: tones.onPrimary,
    secondaryContainer: tones.container,
    onSecondaryContainer: tones.onContainer,
    tertiary: palette.lapis,
    onTertiary: dark ? const Color(0xFF0A1A4D) : const Color(0xFFFFFFFF),
    tertiaryContainer: palette.lapisContainer,
    onTertiaryContainer: palette.ink,
    error: palette.pomegranate,
    onError: palette.onPomegranate,
    errorContainer: palette.pomegranateContainer,
    onErrorContainer: palette.ink,
    surface: palette.surface,
    onSurface: palette.ink,
    onSurfaceVariant: palette.inkMuted,
    surfaceDim: palette.bg,
    surfaceBright: palette.surface,
    surfaceContainerLowest: palette.surface,
    surfaceContainerLow: palette.surface,
    surfaceContainer: palette.surface,
    surfaceContainerHigh: palette.surfaceAlt,
    surfaceContainerHighest: palette.surfaceAlt,
    outline: palette.inkFaint,
    outlineVariant: palette.outline,
    shadow: palette.shadow,
    scrim: const Color(0x66000000),
    inverseSurface: palette.ink,
    onInverseSurface: palette.bg,
    inversePrimary: dark ? accent.day.primary : accent.night.primary,
    surfaceTint: Colors.transparent,
  );

  final focusSide = BorderSide(color: tones.primary, width: 2);
  const buttonShape = RoundedRectangleBorder(borderRadius: Radii.buttonAll);

  WidgetStateProperty<OutlinedBorder> focusRingShape({BorderSide? rest}) =>
      WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.focused)) {
          return buttonShape.copyWith(side: focusSide);
        }
        return rest == null ? buttonShape : buttonShape.copyWith(side: rest);
      });

  final hover = WidgetStateProperty.resolveWith<Color?>((states) {
    if (states.contains(WidgetState.pressed)) {
      return palette.ink.withValues(alpha: 0.10);
    }
    if (states.contains(WidgetState.hovered)) {
      return palette.ink.withValues(alpha: 0.06);
    }
    return null;
  });

  final buttonText = WidgetStatePropertyAll(type.label);
  const buttonPadding = WidgetStatePropertyAll<EdgeInsetsGeometry>(
      EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 10));
  const buttonMin = WidgetStatePropertyAll(Size(48, 40));

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.bg,
    canvasColor: palette.surface,
    dividerColor: palette.outline,
    fontFamily: persian ? AppFonts.persian : AppFonts.latin,
    fontFamilyFallback: [persian ? AppFonts.latin : AppFonts.persian],
    textTheme: type.toTextTheme(),
    extensions: [colors, type],
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    splashFactory: InkSparkle.splashFactory,
    hoverColor: palette.ink.withValues(alpha: 0.06),
    focusColor: Colors.transparent,
    highlightColor: palette.ink.withValues(alpha: 0.06),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    }),
    iconTheme: IconThemeData(color: palette.inkMuted, size: 22),
    appBarTheme: AppBarThemeData(
      backgroundColor: palette.bg,
      foregroundColor: palette.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      titleTextStyle: type.titleL,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        statusBarBrightness: brightness,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            dark ? Brightness.light : Brightness.dark,
      ),
    ),
    dividerTheme: DividerThemeData(
        color: palette.outline, thickness: 1, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: tones.container,
      indicatorShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12))),
      labelTextStyle: WidgetStateProperty.resolveWith((states) =>
          type.caption.copyWith(
              fontWeight: FontWeight.w600,
              color: states.contains(WidgetState.selected)
                  ? palette.ink
                  : palette.inkMuted)),
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
          size: 24,
          color: states.contains(WidgetState.selected)
              ? tones.onContainer
              : palette.inkMuted)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: palette.surface,
      elevation: 0,
      indicatorColor: tones.container,
      indicatorShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12))),
      selectedIconTheme: IconThemeData(color: tones.onContainer, size: 24),
      unselectedIconTheme: IconThemeData(color: palette.inkMuted, size: 24),
      selectedLabelTextStyle: type.caption
          .copyWith(fontWeight: FontWeight.w600, color: palette.ink),
      unselectedLabelTextStyle: type.caption
          .copyWith(fontWeight: FontWeight.w600, color: palette.inkMuted),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        textStyle: buttonText,
        padding: buttonPadding,
        minimumSize: buttonMin,
        elevation: const WidgetStatePropertyAll(0),
        shape: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.focused)
                ? buttonShape.copyWith(
                    side: BorderSide(color: palette.ink, width: 2))
                : buttonShape),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        textStyle: buttonText,
        padding: buttonPadding,
        minimumSize: buttonMin,
        foregroundColor: WidgetStatePropertyAll(tones.primary),
        overlayColor: hover,
        shape: focusRingShape(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        textStyle: buttonText,
        padding: buttonPadding,
        minimumSize: buttonMin,
        foregroundColor: WidgetStatePropertyAll(palette.ink),
        overlayColor: hover,
        side: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.focused)
                ? focusSide
                : BorderSide(color: palette.outline)),
        shape: const WidgetStatePropertyAll(buttonShape),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(palette.inkMuted),
        overlayColor: hover,
        iconSize: const WidgetStatePropertyAll(22),
        shape: focusRingShape(),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: tones.primary,
      foregroundColor: tones.onPrimary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16))),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: palette.surfaceAlt,
      hoverColor: Colors.transparent,
      isDense: true,
      contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14, vertical: 12),
      hintStyle: type.body.copyWith(color: palette.inkFaint),
      labelStyle: type.body.copyWith(color: palette.inkMuted),
      floatingLabelStyle: type.label.copyWith(color: tones.primary),
      helperStyle: type.bodyS.copyWith(color: palette.inkMuted),
      errorStyle: type.bodyS.copyWith(color: palette.pomegranate),
      border: const OutlineInputBorder(
          borderRadius: Radii.cardAll, borderSide: BorderSide.none),
      enabledBorder: const OutlineInputBorder(
          borderRadius: Radii.cardAll, borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
          borderRadius: Radii.cardAll, borderSide: focusSide),
      errorBorder: OutlineInputBorder(
          borderRadius: Radii.cardAll,
          borderSide: BorderSide(color: palette.pomegranate)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: Radii.cardAll,
          borderSide: BorderSide(color: palette.pomegranate, width: 2)),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: tones.primary,
      selectionColor: tones.primary.withValues(alpha: 0.28),
      selectionHandleColor: tones.primary,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: palette.surfaceAlt,
      selectedColor: tones.container,
      disabledColor: palette.surfaceAlt,
      side: BorderSide.none,
      shape: const RoundedRectangleBorder(borderRadius: Radii.chipAll),
      labelStyle: type.label.copyWith(color: palette.ink),
      secondaryLabelStyle: type.label.copyWith(color: tones.onContainer),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 6, vertical: 6),
      labelPadding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
      iconTheme: IconThemeData(color: palette.inkMuted, size: 18),
      showCheckmark: false,
      elevation: 0,
      pressElevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shadowColor: palette.shadow,
      shape: const RoundedRectangleBorder(borderRadius: Radii.sheetAll),
      titleTextStyle: type.titleM,
      contentTextStyle: type.body.copyWith(color: palette.inkMuted),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      modalBackgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(borderRadius: Radii.sheetTop),
      clipBehavior: Clip.antiAlias,
      modalBarrierColor: const Color(0x66000000),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shadowColor: palette.shadow,
      shape: RoundedRectangleBorder(
          borderRadius: Radii.cardAll,
          side: BorderSide(color: palette.outline)),
      textStyle: type.body,
      labelTextStyle: WidgetStatePropertyAll(type.body),
    ),
    menuTheme: MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(palette.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(12),
        shadowColor: WidgetStatePropertyAll(palette.shadow),
        shape: WidgetStatePropertyAll(RoundedRectangleBorder(
            borderRadius: Radii.cardAll,
            side: BorderSide(color: palette.outline))),
        padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(vertical: 6)),
      ),
    ),
    menuButtonTheme: MenuButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(type.body),
        foregroundColor: WidgetStatePropertyAll(palette.ink),
        iconColor: WidgetStatePropertyAll(palette.inkMuted),
        overlayColor: hover,
        minimumSize: const WidgetStatePropertyAll(Size(180, 40)),
        padding: const WidgetStatePropertyAll(
            EdgeInsetsDirectional.symmetric(horizontal: 14)),
      ),
    ),
    tooltipTheme: TooltipThemeData(
      waitDuration: const Duration(milliseconds: 500),
      decoration: BoxDecoration(
          color: palette.ink,
          borderRadius: const BorderRadius.all(Radius.circular(8))),
      textStyle: type.caption.copyWith(color: palette.bg),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8, vertical: 6),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: palette.ink,
      contentTextStyle: type.body.copyWith(color: palette.bg),
      actionTextColor: dark ? accent.day.primary : accent.night.primary,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: Radii.cardAll),
      insetPadding: const EdgeInsets.all(16),
      width: null,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: palette.inkMuted,
      textColor: palette.ink,
      titleTextStyle: type.body,
      subtitleTextStyle: type.bodyS.copyWith(color: palette.inkMuted),
      leadingAndTrailingTextStyle: type.body.copyWith(color: palette.inkMuted),
      contentPadding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      minVerticalPadding: 10,
      horizontalTitleGap: 14,
      shape: const RoundedRectangleBorder(borderRadius: Radii.buttonAll),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? tones.onPrimary
              : palette.inkFaint),
      trackColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? tones.primary
              : palette.surfaceAlt),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? Colors.transparent
              : palette.inkFaint),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6))),
      side: BorderSide(color: palette.inkFaint, width: 2),
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? tones.primary
              : Colors.transparent),
      checkColor: WidgetStatePropertyAll(tones.onPrimary),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith((states) =>
          states.contains(WidgetState.selected)
              ? tones.primary
              : palette.inkFaint),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: tones.primary,
      inactiveTrackColor: palette.outline,
      thumbColor: tones.primary,
      overlayColor: tones.primary.withValues(alpha: 0.12),
      valueIndicatorColor: palette.ink,
      valueIndicatorTextStyle: type.caption.copyWith(color: palette.bg),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: buttonText,
        foregroundColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? tones.onContainer
                : palette.ink),
        backgroundColor: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? tones.container
                : Colors.transparent),
        side: WidgetStatePropertyAll(BorderSide(color: palette.outline)),
        shape: const WidgetStatePropertyAll(buttonShape),
        visualDensity: VisualDensity.standard,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: tones.primary,
      linearTrackColor: palette.outline,
      circularTrackColor: palette.outline,
    ),
    scrollbarTheme: ScrollbarThemeData(
      thickness: const WidgetStatePropertyAll(8),
      radius: const Radius.circular(4),
      thumbColor: WidgetStateProperty.resolveWith((states) =>
          palette.inkFaint.withValues(
              alpha: states.contains(WidgetState.hovered) ||
                      states.contains(WidgetState.dragged)
                  ? 0.7
                  : 0.4)),
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
          borderRadius: Radii.cardAll,
          side: BorderSide(color: palette.outline)),
    ),
  );
}
