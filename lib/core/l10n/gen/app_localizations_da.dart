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

  @override
  String get taskAdded => 'Opgave tilføjet';

  @override
  String tasksAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver tilføjet',
      one: '$count opgave tilføjet',
    );
    return '$_temp0';
  }

  @override
  String tasksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver fuldført',
      one: '$count opgave fuldført',
    );
    return '$_temp0';
  }

  @override
  String tasksMarkedWontDo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver droppet',
      one: 'Opgave droppet',
    );
    return '$_temp0';
  }

  @override
  String tasksReopened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver genåbnet',
      one: 'Opgave genåbnet',
    );
    return '$_temp0';
  }

  @override
  String tasksDeleted(int count) {
    return '$count opgaver slettet. Du kan gendanne dem fra papirkurven i 30 dage.';
  }

  @override
  String tasksRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver gendannet',
      one: 'Opgave gendannet',
    );
    return '$_temp0';
  }

  @override
  String get priorityChanged => 'Prioritet ændret';

  @override
  String get dateChanged => 'Dato ændret';

  @override
  String get dateCleared => 'Dato fjernet';

  @override
  String get taskPinned => 'Fastgjort øverst';

  @override
  String get taskUnpinned => 'Frigjort';

  @override
  String get taskChanged => 'Opgave ændret';

  @override
  String get tagsChanged => 'Mærker ændret';

  @override
  String movedToList(String list) {
    return 'Flyttet til $list';
  }

  @override
  String get taskMoved => 'Opgave flyttet';

  @override
  String get nothingToUndo => 'Der er intet at fortryde.';

  @override
  String get actionAdd => 'Tilføj';

  @override
  String get actionSave => 'Gem';

  @override
  String get actionDelete => 'Slet';

  @override
  String get actionRestore => 'Gendan';

  @override
  String get actionDeleteForever => 'Slet permanent';

  @override
  String get actionEmptyTrash => 'Tøm papirkurven';

  @override
  String get actionComplete => 'Fuldfør';

  @override
  String get actionReopen => 'Genåbn';

  @override
  String get actionWontDo => 'Drop opgaven';

  @override
  String get actionRename => 'Omdøb';

  @override
  String get actionEdit => 'Rediger';

  @override
  String get actionDuplicate => 'Dupliker';

  @override
  String get actionArchive => 'Arkivér';

  @override
  String get actionUnarchive => 'Hent fra arkiv';

  @override
  String get actionMove => 'Flyt';

  @override
  String get actionMoveTo => 'Flyt til';

  @override
  String get actionMoveUp => 'Flyt op';

  @override
  String get actionMoveDown => 'Flyt ned';

  @override
  String get actionIndent => 'Gør til delopgave';

  @override
  String get actionOutdent => 'Ryk et niveau ud';

  @override
  String get actionPin => 'Fastgør øverst';

  @override
  String get actionUnpin => 'Frigør';

  @override
  String get actionSelect => 'Vælg';

  @override
  String get actionSelectAll => 'Vælg alle';

  @override
  String get actionOpen => 'Åbn';

  @override
  String get actionCollapse => 'Fold sammen';

  @override
  String get actionExpand => 'Fold ud';

  @override
  String selectedCount(int count) {
    return '$count valgt';
  }

  @override
  String get priorityLabel => 'Prioritet';

  @override
  String get priorityHigh => 'Høj';

  @override
  String get priorityMedium => 'Mellem';

  @override
  String get priorityLow => 'Lav';

  @override
  String get priorityNone => 'Ingen';

  @override
  String a11yPriority(String priority) {
    String _temp0 = intl.Intl.selectLogic(priority, {
      'high': 'høj prioritet',
      'medium': 'mellem prioritet',
      'low': 'lav prioritet',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String a11yStatus(String status) {
    String _temp0 = intl.Intl.selectLogic(status, {
      'done': 'fuldført',
      'wontDo': 'droppet',
      'other': 'ikke fuldført',
    });
    return '$_temp0';
  }

  @override
  String a11ySubtasks(int done, int total) {
    return '$done af $total delopgaver fuldført';
  }

  @override
  String get a11yPinned => 'fastgjort';

  @override
  String get a11yRepeats => 'gentages';

  @override
  String get a11yHasReminder => 'har en påmindelse';

  @override
  String get a11yHasNotes => 'har noter';

  @override
  String get a11yOverdue => 'forfalden';

  @override
  String get a11yNote => 'note';

  @override
  String get taskTitleHint => 'Opgavens navn';

  @override
  String get notesLabel => 'Noter';

  @override
  String get notesHint => 'Tilføj noter';

  @override
  String get subtasksLabel => 'Delopgaver';

  @override
  String get addSubtaskHint => 'Tilføj en delopgave';

  @override
  String get fieldList => 'Liste';

  @override
  String get fieldDate => 'Dato';

  @override
  String get fieldTags => 'Mærker';

  @override
  String get fieldSection => 'Sektion';

  @override
  String get noDate => 'Ingen dato';

  @override
  String get noSection => 'Ingen sektion';

  @override
  String get noTags => 'Ingen mærker';

  @override
  String get taskNotFound => 'Opgaven findes ikke længere.';

  @override
  String get maxDepthReached =>
      'Delopgaver kan højst ligge fire niveauer dybt.';

  @override
  String createdOn(String date) {
    return 'Oprettet $date';
  }

  @override
  String completedOn(String date) {
    return 'Fuldført $date';
  }

  @override
  String deletedOn(String date) {
    return 'Slettet $date';
  }

  @override
  String get convertToNote => 'Lav om til note';

  @override
  String get convertToTask => 'Lav om til opgave';

  @override
  String get completeSubtasksTitle => 'Fuldfør også de åbne delopgaver?';

  @override
  String completeSubtasksBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count delopgaver er stadig åbne.',
      one: '$count delopgave er stadig åben.',
    );
    return '$_temp0 Dit svar huskes, og du kan ændre det i Indstillinger.';
  }

  @override
  String get completeSubtasksAll => 'Fuldfør alle';

  @override
  String get completeSubtasksOnlyThis => 'Kun denne opgave';

  @override
  String get groupCompleted => 'Fuldførte';

  @override
  String get groupNextDays => 'Næste 7 dage';

  @override
  String get groupLater => 'Senere';

  @override
  String get smartAll => 'Alle';

  @override
  String get smartWontDo => 'Droppede';

  @override
  String get smartTrash => 'Papirkurv';

  @override
  String get sortBy => 'Sortér efter';

  @override
  String get sortManual => 'Min rækkefølge';

  @override
  String get sortDueDate => 'Dato';

  @override
  String get sortPriority => 'Prioritet';

  @override
  String get sortTitle => 'Navn';

  @override
  String get sortCreated => 'Tilføjet';

  @override
  String get groupBy => 'Gruppér efter';

  @override
  String get groupNone => 'Ingenting';

  @override
  String get groupSection => 'Sektion';

  @override
  String get groupTag => 'Mærke';

  @override
  String get groupList => 'Liste';

  @override
  String get showCompleted => 'Vis fuldførte';

  @override
  String get viewOptions => 'Visningsindstillinger';

  @override
  String get newList => 'Ny liste';

  @override
  String get editList => 'Rediger liste';

  @override
  String get listNameHint => 'Listens navn';

  @override
  String get newFolder => 'Ny mappe';

  @override
  String get folderNameHint => 'Mappens navn';

  @override
  String get fieldFolder => 'Mappe';

  @override
  String get noFolder => 'Ingen mappe';

  @override
  String get newSection => 'Tilføj sektion';

  @override
  String get sectionNameHint => 'Sektionens navn';

  @override
  String get newTag => 'Nyt mærke';

  @override
  String get editTag => 'Rediger mærke';

  @override
  String get tagNameHint => 'Mærkets navn';

  @override
  String get fieldColor => 'Farve';

  @override
  String get fieldIcon => 'Ikon';

  @override
  String get noIcon => 'Intet ikon';

  @override
  String get archivedLists => 'Arkiverede';

  @override
  String copyOfName(String name) {
    return '$name (kopi)';
  }

  @override
  String deleteListTitle(String name) {
    return 'Slet $name?';
  }

  @override
  String get deleteListBody =>
      'Opgaverne flyttes til papirkurven og bliver der i 30 dage.';

  @override
  String get listDeleted => 'Liste slettet';

  @override
  String get deleteFolderBody => 'Listerne bliver, de forlader bare mappen.';

  @override
  String get deleteSectionBody => 'Opgaverne bliver i listen uden sektion.';

  @override
  String get deleteTagBody =>
      'Mærket fjernes fra alle opgaver. Opgaverne bliver.';

  @override
  String get emptyTrashTitle => 'Tøm papirkurven?';

  @override
  String emptyTrashBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver slettes permanent.',
      one: '$count opgave slettes permanent.',
    );
    return '$_temp0 Det kan ikke fortrydes.';
  }

  @override
  String get deleteForeverBody => 'Det kan ikke fortrydes.';

  @override
  String get trashInfo => 'Slettede opgaver bliver her i 30 dage.';

  @override
  String get emptyList => 'Ingen opgaver her endnu.';

  @override
  String get emptyTrash => 'Papirkurven er tom.';

  @override
  String get emptyCompleted => 'Intet fuldført endnu.';

  @override
  String get emptyWontDo => 'Her er ingenting.';

  @override
  String get emptyTag => 'Ingen opgaver med dette mærke.';

  @override
  String get emptyAll => 'Ingen åbne opgaver.';

  @override
  String get emptyNoLists => 'Lav en liste til det, du vil holde samlet.';

  @override
  String get emptyNoTags => 'Skriv # i en opgave for at mærke den.';

  @override
  String get quickThisWeekend => 'I weekenden';

  @override
  String get quickNextWeek => 'Næste uge';

  @override
  String get pickDate => 'Vælg dato';

  @override
  String createTagNamed(String name) {
    return 'Opret mærket “$name”';
  }

  @override
  String get listNotFound => 'Listen findes ikke længere.';

  @override
  String get fieldTime => 'Tidspunkt';

  @override
  String get noTime => 'Intet tidspunkt';

  @override
  String get fieldDuration => 'Varighed';

  @override
  String get noDuration => 'Ingen varighed';

  @override
  String get fieldRepeat => 'Gentag';

  @override
  String get fieldReminder => 'Påmindelse';

  @override
  String get fieldDeadline => 'Frist';

  @override
  String get actionClear => 'Ryd';

  @override
  String get previousMonth => 'Forrige måned';

  @override
  String get nextMonth => 'Næste måned';

  @override
  String get goToToday => 'Gå til i dag';

  @override
  String switchCalendarTo(String calendar) {
    return 'Skift kalender: $calendar';
  }

  @override
  String get repeatNone => 'Gentages ikke';

  @override
  String get repeatEveryDay => 'Hver dag';

  @override
  String repeatEveryNDays(int count) {
    return 'Hver $count. dag';
  }

  @override
  String get repeatEveryWeek => 'Hver uge';

  @override
  String repeatEveryNWeeks(int count) {
    return 'Hver $count. uge';
  }

  @override
  String get repeatEveryMonth => 'Hver måned';

  @override
  String repeatEveryNMonths(int count) {
    return 'Hver $count. måned';
  }

  @override
  String get repeatEveryYear => 'Hvert år';

  @override
  String repeatEveryNYears(int count) {
    return 'Hvert $count. år';
  }

  @override
  String get repeatWorkdays => 'Alle hverdage';

  @override
  String repeatOnDays(String every, String days) {
    return '$every, $days';
  }

  @override
  String repeatOnDayOfMonth(String every, int day) {
    return '$every, den $day.';
  }

  @override
  String repeatOnLastDay(String every) {
    return '$every, sidste dag';
  }

  @override
  String repeatOnNthWeekday(String every, String nth, String weekday) {
    String _temp0 = intl.Intl.selectLogic(nth, {
      'n1': 'første',
      'n2': 'anden',
      'n3': 'tredje',
      'n4': 'fjerde',
      'other': 'sidste',
    });
    return '$every, $_temp0 $weekday';
  }

  @override
  String repeatOnDate(String every, String date) {
    return '$every, $date';
  }

  @override
  String repeatAfterCompletion(String rule) {
    return '$rule, efter fuldførelse';
  }

  @override
  String repeatUntil(String rule, String date) {
    return '$rule, indtil $date';
  }

  @override
  String repeatTimes(String rule, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gange',
      one: '$count gang',
    );
    return '$rule, $_temp0';
  }

  @override
  String pasteManyTitle(int count) {
    return 'Tilføj $count opgaver?';
  }

  @override
  String pasteManyBody(int count) {
    return 'Teksten, du indsatte, har $count linjer.';
  }

  @override
  String pasteManyAll(int count) {
    return 'Tilføj $count opgaver';
  }

  @override
  String get pasteManyOne => 'Behold som én opgave';

  @override
  String recognisedHint(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'day': 'dato',
      'clock': 'tidspunkt',
      'recurrence': 'gentagelse',
      'length': 'varighed',
      'priority': 'prioritet',
      'tag': 'mærke',
      'other': 'liste',
    });
    return 'Genkendt som $_temp0. Tryk for at beholde det som tekst.';
  }

  @override
  String dayArcCount(int done, int total) {
    return '$done af $total';
  }

  @override
  String dayArcSemantics(int done, int total) {
    return '$done af $total opgaver fuldført i dag';
  }

  @override
  String get dayDone => 'Dagen er klaret.';

  @override
  String get rescheduleAll => 'Flyt alle til i dag';

  @override
  String movedToToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver flyttet til i dag',
      one: 'Flyttet til i dag',
    );
    return '$_temp0';
  }

  @override
  String get todaySummaryTitle => 'Dagen indtil nu';

  @override
  String todaySummaryBody(int done, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      done,
      locale: localeName,
      other: '$done opgaver fuldført',
      one: '$done opgave fuldført',
    );
    return '$_temp0, $left tilbage.';
  }

  @override
  String get emptyUpcomingDay => 'Intet planlagt';

  @override
  String get addToDay => 'Tilføj til denne dag';

  @override
  String get actionSkipOccurrence => 'Spring over denne gang';

  @override
  String occurrenceSkipped(String date) {
    return 'Sprunget over. Næste gang: $date';
  }

  @override
  String get previousWeek => 'Forrige uge';

  @override
  String get nextWeek => 'Næste uge';

  @override
  String get notificationChannelReminders => 'Påmindelser';

  @override
  String get notificationChannelSummary => 'Daglig oversigt';

  @override
  String get actionSnooze => 'Udsæt';

  @override
  String reminderWhen(String day, String clock) {
    return '$day kl. $clock';
  }

  @override
  String get summaryTitle => 'Din dag';

  @override
  String summaryToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opgaver i dag',
      one: '1 opgave i dag',
      zero: 'Intet planlagt i dag',
    );
    return '$_temp0';
  }

  @override
  String summaryOverdue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count forsinkede',
      one: '1 forsinket',
    );
    return '$_temp0';
  }

  @override
  String get testNotificationTitle => 'Testnotifikation';

  @override
  String get testNotificationBody => 'Sådan ser påmindelser ud.';

  @override
  String get fieldReminders => 'Påmindelser';

  @override
  String get reminderNone => 'Ingen';

  @override
  String get reminderAtTime => 'På tidspunktet';

  @override
  String reminderBefore(String length) {
    return '$length før';
  }

  @override
  String reminderDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage før',
      one: '1 dag før',
    );
    return '$_temp0';
  }

  @override
  String get reminderSpecificTime => 'På et bestemt tidspunkt…';

  @override
  String get reminderLimit => 'Højst fem påmindelser.';

  @override
  String get notificationPermissionTitle => 'Tillad notifikationer?';

  @override
  String get notificationPermissionBody =>
      'Påmindelser kommer som notifikationer, og intet andet bliver sendt.';

  @override
  String get actionAllow => 'Tillad';

  @override
  String get actionNotNow => 'Ikke nu';

  @override
  String get snoozeTitle => 'Mind mig igen';

  @override
  String snoozeIn(String length) {
    return 'Om $length';
  }

  @override
  String get snoozeThisEvening => 'I aften';

  @override
  String get snoozeTomorrowMorning => 'I morgen tidlig';

  @override
  String get snoozePickTime => 'Vælg et tidspunkt…';

  @override
  String snoozedUntil(String when) {
    return 'Udsat til $when.';
  }

  @override
  String get settingsNotifications => 'Notifikationer';

  @override
  String get settingsDefaultReminder => 'Standardpåmindelse';

  @override
  String get settingsDailySummary => 'Daglig oversigt';

  @override
  String get settingsDailySummaryTime => 'Tidspunkt for oversigten';

  @override
  String get settingsAllDayReminderTime => 'Påmindelse for heldagsopgaver';

  @override
  String get settingsSnoozeLength => 'Udsæt i';

  @override
  String get settingsRemindersTrouble => 'Kommer påmindelserne ikke?';

  @override
  String get troubleSendTest => 'Send en testnotifikation';

  @override
  String get troubleAllowed => 'Tilladt';

  @override
  String get troubleBlocked => 'Blokeret';

  @override
  String get troubleExactAlarms => 'Præcise alarmer';

  @override
  String get troubleExactDenied =>
      'Ikke tilladt: påmindelser kan komme nogle minutter for sent.';

  @override
  String get troubleAllowExact => 'Tillad præcise alarmer';

  @override
  String get troubleBattery =>
      'Nogle telefoner stopper apps i baggrunden for at spare strøm. Kommer påmindelserne for sent eller slet ikke, så sæt appens batteriforbrug til Ubegrænset i systemindstillingerne.';

  @override
  String get troubleOpenSystem => 'Åbn systemets notifikationsindstillinger';

  @override
  String get troubleWindowsButtons =>
      'Påmindelser overlades til Windows, så de vises til tiden, også når appen er lukket. Knapperne Fuldfør og Udsæt virker, mens appen kører, også fra meddelelsesområdet.';
}
