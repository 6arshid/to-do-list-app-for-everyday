// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get navToday => 'I dag';

  @override
  String get navUpcoming => 'Kommende';

  @override
  String get navInbox => 'Indbakke';

  @override
  String get navLists => 'Lister';

  @override
  String get navCalendar => 'Kalender';

  @override
  String get navHabits => 'Vaner';

  @override
  String get navFocus => 'Fokus';

  @override
  String get navStatistics => 'Statistik';

  @override
  String get navCountdowns => 'Nedtællinger';

  @override
  String get navMatrix => 'Matrix';

  @override
  String get navSearch => 'Søg';

  @override
  String get navTags => 'Mærker';

  @override
  String get navFilters => 'Filtre';

  @override
  String get settings => 'Indstillinger';

  @override
  String get addTaskHint => 'Tilføj en opgave';

  @override
  String get overdue => 'Forfaldne';

  @override
  String get planMyDay => 'Planlæg min dag';

  @override
  String get taskCompleted => 'Opgave fuldført';

  @override
  String get undo => 'Fortryd';

  @override
  String get emptyToday => 'Ikke mere på listen i dag.';

  @override
  String get emptyInbox =>
      'Indbakken er tom. Skriv det ned, du har i tankerne.';

  @override
  String get deletedInfo =>
      'Slettet. Du kan gendanne den fra papirkurven i 30 dage.';

  @override
  String get actionCancel => 'Annuller';

  @override
  String get actionClose => 'Luk';

  @override
  String get actionBack => 'Tilbage';

  @override
  String get actionMore => 'Mere';

  @override
  String get actionDone => 'Færdig';

  @override
  String get actionSkip => 'Spring over';

  @override
  String get actionNext => 'Næste';

  @override
  String jalaliMonth(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      'm1': 'Farvardin',
      'm2': 'Ordibehesht',
      'm3': 'Khordad',
      'm4': 'Tir',
      'm5': 'Mordad',
      'm6': 'Shahrivar',
      'm7': 'Mehr',
      'm8': 'Aban',
      'm9': 'Azar',
      'm10': 'Dey',
      'm11': 'Bahman',
      'm12': 'Esfand',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dayToday => 'I dag';

  @override
  String get dayTomorrow => 'I morgen';

  @override
  String get dayYesterday => 'I går';

  @override
  String weekNumber(int week) {
    return 'Uge $week';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours t';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours t $minutes min';
  }

  @override
  String get settingsGeneral => 'Generelt';

  @override
  String get settingsAppearance => 'Udseende';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get languageSystem => 'Samme som enheden';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get languageDanish => 'Dansk';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Samme som enheden';

  @override
  String get themeLight => 'Lyst';

  @override
  String get themeDark => 'Mørkt';

  @override
  String get settingsTrueBlack => 'Helt sort i mørkt tema';

  @override
  String get settingsAccent => 'Accentfarve';

  @override
  String get colorFiroozeh => 'Turkis';

  @override
  String get colorLapis => 'Lapis';

  @override
  String get colorPomegranate => 'Granatæble';

  @override
  String get colorSaffron => 'Safran';

  @override
  String get colorPistachio => 'Pistacie';

  @override
  String get colorPlum => 'Blomme';

  @override
  String get colorRose => 'Rosa';

  @override
  String get colorSumac => 'Sumak';

  @override
  String get colorSky => 'Himmelblå';

  @override
  String get colorOlive => 'Oliven';

  @override
  String get colorSlate => 'Skifer';

  @override
  String get colorInk => 'Blæk';

  @override
  String get settingsTextSize => 'Tekststørrelse';

  @override
  String get settingsDensity => 'Tæthed';

  @override
  String get densityComfortable => 'Luftig';

  @override
  String get densityCompact => 'Kompakt';

  @override
  String get settingsPrimaryCalendar => 'Kalender';

  @override
  String get calendarGregorian => 'Gregoriansk';

  @override
  String get calendarJalali => 'Persisk (jalali)';

  @override
  String get settingsSecondaryCalendar => 'Vis datoen i den anden kalender';

  @override
  String get settingsFirstDay => 'Ugen starter';

  @override
  String get optionAutomatic => 'Automatisk';

  @override
  String get settingsTimeFormat => 'Tidsformat';

  @override
  String get timeFormat12 => '12 timer';

  @override
  String get timeFormat24 => '24 timer';

  @override
  String get settingsDigits => 'Tal';

  @override
  String get digitsPersian => 'Persiske (۱۲۳)';

  @override
  String get digitsLatin => 'Latinske (123)';

  @override
  String get settingsWeekNumbers => 'Vis ugenumre';

  @override
  String aboutVersion(String version) {
    return 'Version $version';
  }

  @override
  String aboutMadeBy(String developer) {
    return 'Lavet af $developer';
  }

  @override
  String get aboutPrivacy => 'Alt, hvad du skriver, bliver på denne enhed.';

  @override
  String get aboutLicences => 'Open source-licenser';

  @override
  String aboutCopyright(String year, String developer) {
    return '© $year $developer. Alle rettigheder forbeholdes.';
  }

  @override
  String get aboutSendEmail => 'Send en e-mail';

  @override
  String get aboutOpenWebsite => 'Åbn webstedet';

  @override
  String get linkCopiedInstead =>
      'Ingen app kunne åbne adressen, så den er kopieret.';
}
