import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/shell/destinations.dart';
import '../../../core/design/app_colors.dart';
import '../../../core/design/metrics.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/app_page.dart';
import '../../../core/l10n/calendar/calendar_system.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/locale_profile.dart';
import '../../../core/providers.dart';
import '../../dates/presentation/time_of_day_picker.dart';
import '../../reminders/presentation/reminder_editor.dart';
import '../../tasks/domain/task.dart';
import '../application/settings_controller.dart';
import '../domain/app_settings.dart';
import 'settings_widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.inShell = false});

  /// True when shown inside the wide shell, where About opens beside the
  /// sidebar instead of over everything.
  final bool inShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(localeProfileProvider);
    final fmt = ref.watch(fmtProvider);
    final idiom = ref.watch(inputIdiomProvider);
    final controller = ref.read(settingsProvider.notifier);
    final colors = context.colors;

    return AppPage(
      title: l10n.settings,
      body: ListView(
        padding: const EdgeInsetsDirectional.only(bottom: Space.x12),
        children: [
          SettingsSection(
            title: l10n.settingsGeneral,
            children: [
              SettingsChoice<LanguageSetting>(
                title: l10n.settingsLanguage,
                value: settings.language,
                onChanged: (v) => controller.setEnum(SettingKeys.language, v),
                options: [
                  ChoiceOption(LanguageSetting.system, l10n.languageSystem),
                  ChoiceOption(LanguageSetting.en, l10n.languageEnglish),
                  ChoiceOption(LanguageSetting.fa, l10n.languagePersian),
                  ChoiceOption(LanguageSetting.da, l10n.languageDanish),
                ],
              ),
              SettingsChoice<CalendarKind>(
                title: l10n.settingsPrimaryCalendar,
                value: profile.calendar,
                onChanged: (v) =>
                    controller.setEnum(SettingKeys.primaryCalendar, v),
                options: [
                  ChoiceOption(CalendarKind.gregorian, l10n.calendarGregorian),
                  ChoiceOption(CalendarKind.jalali, l10n.calendarJalali),
                ],
              ),
              SettingsSwitch(
                title: l10n.settingsSecondaryCalendar,
                value: settings.showSecondaryCalendar,
                onChanged: (v) =>
                    controller.setBool(SettingKeys.showSecondaryCalendar, v),
              ),
              SettingsChoice<FirstDaySetting>(
                title: l10n.settingsFirstDay,
                value: settings.firstDayOfWeek,
                onChanged: (v) =>
                    controller.setEnum(SettingKeys.firstDayOfWeek, v),
                options: [
                  ChoiceOption(FirstDaySetting.auto, l10n.optionAutomatic),
                  ChoiceOption(FirstDaySetting.saturday,
                      fmt.capitalise(fmt.weekday(DateTime.saturday))),
                  ChoiceOption(FirstDaySetting.sunday,
                      fmt.capitalise(fmt.weekday(DateTime.sunday))),
                  ChoiceOption(FirstDaySetting.monday,
                      fmt.capitalise(fmt.weekday(DateTime.monday))),
                ],
              ),
              SettingsChoice<TimeFormatSetting>(
                title: l10n.settingsTimeFormat,
                value: settings.timeFormat,
                onChanged: (v) => controller.setEnum(SettingKeys.timeFormat, v),
                options: [
                  ChoiceOption(TimeFormatSetting.auto, l10n.optionAutomatic),
                  ChoiceOption(TimeFormatSetting.h12, l10n.timeFormat12),
                  ChoiceOption(TimeFormatSetting.h24, l10n.timeFormat24),
                ],
              ),
              if (profile.language == AppLanguage.fa)
                SettingsChoice<DigitsSetting>(
                  title: l10n.settingsDigits,
                  value: settings.persianDigits,
                  onChanged: (v) =>
                      controller.setEnum(SettingKeys.persianDigits, v),
                  options: [
                    ChoiceOption(DigitsSetting.persian, l10n.digitsPersian),
                    ChoiceOption(DigitsSetting.latin, l10n.digitsLatin),
                  ],
                ),
              SettingsSwitch(
                title: l10n.settingsWeekNumbers,
                value: profile.showWeekNumbers,
                onChanged: (v) =>
                    controller.setBool(SettingKeys.showWeekNumbers, v),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.settingsAppearance,
            children: [
              SettingsChoice<ThemeSetting>(
                title: l10n.settingsTheme,
                value: settings.theme,
                onChanged: (v) => controller.setEnum(SettingKeys.theme, v),
                options: [
                  ChoiceOption(ThemeSetting.system, l10n.themeSystem),
                  ChoiceOption(ThemeSetting.light, l10n.themeLight),
                  ChoiceOption(ThemeSetting.dark, l10n.themeDark),
                ],
              ),
              SettingsSwitch(
                title: l10n.settingsTrueBlack,
                value: settings.trueBlack,
                onChanged: (v) => controller.setBool(SettingKeys.trueBlack, v),
              ),
              SettingsRow(
                title: l10n.settingsAccent,
                below: Wrap(
                  children: [
                    for (final choice in AccentChoice.values)
                      ColorSwatchTile(
                        color: _accent(choice).tones(colors.brightness).primary,
                        checkColor:
                            _accent(choice).tones(colors.brightness).onPrimary,
                        label: _accentLabel(l10n, choice),
                        selected: settings.accent == choice,
                        onTap: () =>
                            controller.setEnum(SettingKeys.accent, choice),
                      ),
                  ],
                ),
              ),
              SettingsRow(
                title: l10n.settingsTextSize,
                trailing: Text(
                  fmt.digits('${(settings.textScale * 100).round()}%'),
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: colors.inkMuted),
                ),
                below: Slider(
                  value: settings.textScale,
                  min: 0.85,
                  max: 1.5,
                  semanticFormatterCallback: (value) =>
                      fmt.digits('${(value * 100).round()}%'),
                  onChanged: (v) => controller.setDouble(
                      SettingKeys.textScale, (v * 20).round() / 20),
                ),
              ),
              if (idiom == InputIdiom.pointer)
                SettingsChoice<DensitySetting>(
                  title: l10n.settingsDensity,
                  value: settings.density,
                  onChanged: (v) => controller.setEnum(SettingKeys.density, v),
                  options: [
                    ChoiceOption(
                        DensitySetting.comfortable, l10n.densityComfortable),
                    ChoiceOption(DensitySetting.compact, l10n.densityCompact),
                  ],
                ),
            ],
          ),
          SettingsSection(
            title: l10n.settingsNotifications,
            children: [
              SettingsChoice<int>(
                title: l10n.settingsDefaultReminder,
                value: settings.defaultReminderOffset ?? -1,
                onChanged: (v) => controller.set(
                    SettingKeys.defaultReminderOffset, v < 0 ? 'none' : '$v'),
                options: [
                  ChoiceOption(-1, l10n.reminderNone),
                  for (final offset in timedReminderPresets)
                    ChoiceOption(
                      offset,
                      reminderLabel(ReminderSpec.relative(offset),
                          fmt: fmt,
                          l10n: l10n,
                          today: ref.watch(todayProvider),
                          allDay: false,
                          allDayMinutes: settings.allDayReminderMinutes),
                    ),
                ],
              ),
              SettingsLink(
                title: l10n.settingsAllDayReminderTime,
                value: fmt.time(settings.allDayReminderMinutes),
                onTap: () async {
                  final minutes = await pickTimeOfDay(
                      context, ref, settings.allDayReminderMinutes);
                  if (minutes != null) {
                    await controller.setInt(
                        SettingKeys.allDayReminderMinutes, minutes);
                  }
                },
              ),
              SettingsChoice<int>(
                title: l10n.settingsSnoozeLength,
                value: settings.snoozeMinutes,
                onChanged: (v) => controller.setInt(SettingKeys.snoozeMinutes, v),
                options: [
                  for (final minutes in const [5, 10, 15, 30, 60])
                    ChoiceOption(minutes, fmt.duration(minutes)),
                ],
              ),
              SettingsSwitch(
                title: l10n.settingsDailySummary,
                value: settings.dailySummaryEnabled,
                onChanged: (v) =>
                    controller.setBool(SettingKeys.dailySummaryEnabled, v),
              ),
              if (settings.dailySummaryEnabled)
                SettingsLink(
                  title: l10n.settingsDailySummaryTime,
                  value: fmt.time(settings.dailySummaryMinutes),
                  onTap: () async {
                    final minutes = await pickTimeOfDay(
                        context, ref, settings.dailySummaryMinutes);
                    if (minutes != null) {
                      await controller.setInt(
                          SettingKeys.dailySummaryMinutes, minutes);
                    }
                  },
                ),
              SettingsLink(
                title: l10n.settingsRemindersTrouble,
                onTap: () => context.push(
                    inShell ? Routes.remindersHelpInShell : Routes.remindersHelp),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.settingsAbout,
            children: [
              SettingsLink(
                title: l10n.settingsAbout,
                onTap: () => context
                    .push(inShell ? Routes.aboutInShell : Routes.about),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Accent _accent(AccentChoice choice) => Accent.values[choice.index];

  static String _accentLabel(AppLocalizations l10n, AccentChoice choice) =>
      switch (choice) {
        AccentChoice.firoozeh => l10n.colorFiroozeh,
        AccentChoice.lapis => l10n.colorLapis,
        AccentChoice.pomegranate => l10n.colorPomegranate,
        AccentChoice.pistachio => l10n.colorPistachio,
        AccentChoice.plum => l10n.colorPlum,
        AccentChoice.slate => l10n.colorSlate,
      };
}
