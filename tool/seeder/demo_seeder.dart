// Fills the database with realistic demo content, or with thousands of tasks
// for performance work. Development tooling: never part of a normal start.
//
// Run the app with demo content in the device language:
//   flutter run -d windows -t tool/seed_main.dart --dart-define=SEED=demo
// With demo content in a given language (en, fa, da):
//   flutter run -d windows -t tool/seed_main.dart --dart-define=SEED=demo --dart-define=SEED_LANG=fa
// With 5,000 tasks:
//   flutter run -d windows -t tool/seed_main.dart --dart-define=SEED=bulk
import 'package:everyday_todo/core/time/clock.dart';
import 'package:everyday_todo/core/time/day.dart';
import 'package:everyday_todo/features/lists/domain/list_repository.dart';
import 'package:everyday_todo/features/lists/domain/task_list.dart';
import 'package:everyday_todo/features/tags/domain/tag.dart';
import 'package:everyday_todo/features/tasks/domain/task.dart';
import 'package:everyday_todo/features/tasks/domain/task_repository.dart';

class DemoSeeder {
  DemoSeeder({
    required this.tasks,
    required this.lists,
    required this.tags,
    required this.clock,
  });

  final TaskRepository tasks;
  final ListRepository lists;
  final TagRepository tags;
  final Clock clock;

  /// A small, believable set of lists, tags and tasks around today, written
  /// natively in [language] (`en`, `fa` or `da`).
  Future<void> seedDemo(String language) async {
    final t = _texts[language] ?? _texts['en']!;
    final today = clock.today();

    final personal = await lists.createFolder(t['folder']!);
    final work = await lists.createList(name: t['work']!, color: 'lapis');
    final home = await lists.createList(
        name: t['home']!, color: 'firoozeh', folderId: personal.id);
    final groceries = await lists.createList(
        name: t['groceries']!, color: 'pistachio', folderId: personal.id);
    final trip = await lists.createList(
        name: t['trip']!, color: 'saffron', folderId: personal.id);

    final thisWeek = await lists.createSection(work.id, t['secThisWeek']!);
    final later = await lists.createSection(work.id, t['secLater']!);

    final tagHome = await tags.findOrCreate(t['tagHome']!, color: 'firoozeh');
    final tagErrand = await tags.findOrCreate(t['tagErrand']!, color: 'sumac');
    final tagCalls = await tags.findOrCreate(t['tagCalls']!, color: 'plum');

    // Overdue.
    await tasks.create(TaskDraft(
      title: t['bill']!,
      listId: home.id,
      dueDate: today.addDays(-2),
      priority: Priority.high,
      tagIds: [tagHome.id],
    ));
    await tasks.create(TaskDraft(
      title: t['dentist']!,
      listId: inboxListId,
      dueDate: today.addDays(-1),
      tagIds: [tagCalls.id],
    ));

    // Today.
    await tasks.create(TaskDraft(
      title: t['standup']!,
      listId: work.id,
      sectionId: thisWeek.id,
      dueDate: today,
      dueMinutes: 9 * 60,
      reminders: const [ReminderSpec.relative(0)],
    ));
    final parcel = await tasks.create(TaskDraft(
      title: t['parcel']!,
      listId: home.id,
      dueDate: today,
      dueMinutes: 14 * 60 + 30,
      priority: Priority.high,
      notes: t['parcelNotes']!,
      tagIds: [tagErrand.id],
      reminders: const [ReminderSpec.relative(15)],
    ));
    final id = await tasks.create(TaskDraft(
        title: t['parcelSub1']!, listId: home.id, parentId: parcel.id));
    await tasks.update(
        id.id,
        TaskPatch(
            status: TaskStatus.done, completedAt: Opt(clock.nowUtc())));
    await tasks.create(TaskDraft(
        title: t['parcelSub2']!, listId: home.id, parentId: parcel.id));

    final plants = await tasks.create(TaskDraft(
      title: t['plants']!,
      listId: home.id,
      dueDate: today,
      tagIds: [tagHome.id],
      rrule: 'FREQ=WEEKLY;INTERVAL=1',
      priority: Priority.low,
    ));
    for (var i = 0; i < 5; i++) {
      final sub = await tasks.create(TaskDraft(
          title: t['plantsSub${i + 1}']!,
          listId: home.id,
          parentId: plants.id));
      if (i < 2) {
        await tasks.update(
            sub.id,
            TaskPatch(
                status: TaskStatus.done, completedAt: Opt(clock.nowUtc())));
      }
    }
    final done = await tasks.create(TaskDraft(
        title: t['doneToday']!, listId: work.id, dueDate: today));
    await tasks.update(done.id,
        TaskPatch(status: TaskStatus.done, completedAt: Opt(clock.nowUtc())));

    // The coming days.
    await tasks.create(TaskDraft(
      title: t['report']!,
      listId: work.id,
      sectionId: thisWeek.id,
      dueDate: today.addDays(1),
      dueMinutes: 11 * 60,
      priority: Priority.medium,
    ));
    await tasks.create(TaskDraft(
      title: t['review']!,
      listId: work.id,
      sectionId: thisWeek.id,
      dueDate: today.addDays(3),
    ));
    await tasks.create(TaskDraft(
      title: t['mother']!,
      listId: inboxListId,
      dueDate: today.addDays(2),
      dueMinutes: 18 * 60,
      tagIds: [tagCalls.id],
    ));
    await tasks.create(TaskDraft(
      title: t['plan']!,
      listId: work.id,
      sectionId: later.id,
      dueDate: today.addDays(12),
    ));
    await tasks.create(
        TaskDraft(title: t['idea']!, listId: work.id, sectionId: later.id));

    // Undated lists.
    for (final key in ['milk', 'bread', 'apples', 'coffee', 'rice']) {
      await tasks.create(TaskDraft(title: t[key]!, listId: groceries.id));
    }
    for (final key in ['passport', 'charger', 'tickets']) {
      await tasks.create(TaskDraft(
          title: t[key]!, listId: trip.id, dueDate: today.addDays(20)));
    }
    await tasks.create(TaskDraft(title: t['inbox1']!, listId: inboxListId));
    await tasks.create(TaskDraft(
        title: t['inbox2']!, listId: inboxListId, kind: TaskKind.note));
  }

  /// [count] tasks spread over ten lists in three folders, for performance
  /// and stress work. A fifth are completed; some have subtasks.
  Future<void> seedBulk({int count = 5000}) async {
    final today = clock.today();
    final folders = [
      for (var i = 1; i <= 3; i++) await lists.createFolder('Folder $i')
    ];
    const palette = [
      'firoozeh', 'lapis', 'pomegranate', 'saffron', 'pistachio',
      'plum', 'rose', 'sumac', 'sky', 'olive',
    ];
    final created = <TaskList>[
      for (var i = 0; i < 10; i++)
        await lists.createList(
          name: 'List ${i + 1}',
          color: palette[i],
          folderId: folders[i % 3].id,
        )
    ];
    final tagList = <Tag>[
      for (var i = 1; i <= 8; i++) await tags.findOrCreate('tag$i')
    ];
    const words = [
      'Review', 'Call', 'Write', 'Plan', 'Buy', 'Fix', 'Send', 'Read',
      'Book', 'Clean', 'Prepare', 'Check', 'Update', 'Order', 'Sort',
    ];
    const objects = [
      'the quarterly report', 'the plumber', 'a thank-you note',
      'next sprint', 'printer paper', 'the bike light', 'the invoice',
      'chapter four', 'train tickets', 'the garage', 'the slides',
      'smoke alarms', 'the budget sheet', 'new filters', 'old photos',
    ];

    String? parentId;
    for (var i = 0; i < count; i++) {
      final list = created[i % created.length];
      final isChild = i % 9 == 4 && parentId != null;
      final dated = i % 3 != 0;
      final task = await tasks.create(TaskDraft(
        title: '${words[i % words.length]} ${objects[(i ~/ 15) % objects.length]} #${i + 1}',
        listId: isChild ? created[(i - 1) % created.length].id : list.id,
        parentId: isChild ? parentId : null,
        dueDate: dated ? today.addDays((i % 61) - 20) : null,
        dueMinutes: dated && i % 4 == 0 ? 8 * 60 + (i % 20) * 30 : null,
        priority: Priority.values[i % 4],
        tagIds: i % 5 == 0 ? [tagList[i % tagList.length].id] : const [],
        notes: i % 11 == 0 ? 'Notes for task ${i + 1}.' : '',
      ));
      if (!isChild) parentId = task.id;
      if (i % 5 == 3) {
        await tasks.update(
            task.id,
            TaskPatch(
              status: TaskStatus.done,
              completedAt: Opt(clock.nowUtc().subtract(Duration(hours: i % 500))),
            ));
      }
    }
  }
}

/// Day helper for seeds that want fixed dates.
Day seedDay(int year, int month, int day) => Day(year, month, day);

const _texts = <String, Map<String, String>>{
  'en': {
    'folder': 'Personal',
    'work': 'Work',
    'home': 'Home',
    'groceries': 'Groceries',
    'trip': 'Copenhagen trip',
    'secThisWeek': 'This week',
    'secLater': 'Later',
    'tagHome': 'home',
    'tagErrand': 'errand',
    'tagCalls': 'calls',
    'bill': 'Pay electricity bill',
    'dentist': 'Call the dentist',
    'standup': 'Stand-up',
    'parcel': 'Pick up parcel',
    'parcelNotes': 'Locker 14, code in the text message.',
    'parcelSub1': 'Bring ID',
    'parcelSub2': 'Ask about returns',
    'plants': 'Water the plants',
    'plantsSub1': 'Living room',
    'plantsSub2': 'Kitchen herbs',
    'plantsSub3': 'Balcony',
    'plantsSub4': 'Bedroom fern',
    'plantsSub5': 'Refill the can',
    'doneToday': 'Send the agenda',
    'report': 'Draft the monthly report',
    'review': 'Review the design notes',
    'mother': 'Call mom',
    'plan': 'Plan next quarter',
    'idea': 'Idea: shorter weekly meeting',
    'milk': 'Milk',
    'bread': 'Rye bread',
    'apples': 'Apples',
    'coffee': 'Coffee beans',
    'rice': 'Rice',
    'passport': 'Check the passports',
    'charger': 'Pack chargers',
    'tickets': 'Print the train tickets',
    'inbox1': 'Renew the library card',
    'inbox2': 'Wi-Fi at the cabin: ask Jonas',
  },
  'fa': {
    'folder': 'شخصی',
    'work': 'کار',
    'home': 'خانه',
    'groceries': 'خرید روزانه',
    'trip': 'سفر شیراز',
    'secThisWeek': 'این هفته',
    'secLater': 'بعدتر',
    'tagHome': 'خانه',
    'tagErrand': 'بیرون',
    'tagCalls': 'تماس',
    'bill': 'پرداخت قبض برق',
    'dentist': 'تماس با دندان‌پزشک',
    'standup': 'جلسهٔ صبحگاهی',
    'parcel': 'تحویل گرفتن بسته',
    'parcelNotes': 'صندوق ۱۴، رمز در پیامک است.',
    'parcelSub1': 'همراه داشتن کارت ملی',
    'parcelSub2': 'پرسیدن دربارهٔ مرجوعی',
    'plants': 'آب دادن به گلدان‌ها',
    'plantsSub1': 'پذیرایی',
    'plantsSub2': 'سبزی‌های آشپزخانه',
    'plantsSub3': 'بالکن',
    'plantsSub4': 'سرخس اتاق خواب',
    'plantsSub5': 'پر کردن آب‌پاش',
    'doneToday': 'فرستادن دستور جلسه',
    'report': 'نوشتن پیش‌نویس گزارش ماهانه',
    'review': 'مرور یادداشت‌های طراحی',
    'mother': 'تماس با مادر',
    'plan': 'برنامه‌ریزی فصل آینده',
    'idea': 'ایده: جلسهٔ هفتگی کوتاه‌تر',
    'milk': 'شیر',
    'bread': 'نان سنگک',
    'apples': 'سیب',
    'coffee': 'قهوه',
    'rice': 'برنج',
    'passport': 'بررسی بلیت‌ها',
    'charger': 'برداشتن شارژرها',
    'tickets': 'رزرو هتل',
    'inbox1': 'تمدید کارت کتابخانه',
    'inbox2': 'رمز وای‌فای ویلا: از سینا بپرسم',
  },
  'da': {
    'folder': 'Privat',
    'work': 'Arbejde',
    'home': 'Hjem',
    'groceries': 'Indkøb',
    'trip': 'Tur til Aarhus',
    'secThisWeek': 'Denne uge',
    'secLater': 'Senere',
    'tagHome': 'hjem',
    'tagErrand': 'ærinde',
    'tagCalls': 'opkald',
    'bill': 'Betal elregningen',
    'dentist': 'Ring til tandlægen',
    'standup': 'Morgenmøde',
    'parcel': 'Hent pakken',
    'parcelNotes': 'Boks 14, koden står i sms’en.',
    'parcelSub1': 'Husk legitimation',
    'parcelSub2': 'Spørg om returnering',
    'plants': 'Vand planterne',
    'plantsSub1': 'Stuen',
    'plantsSub2': 'Krydderurter i køkkenet',
    'plantsSub3': 'Altanen',
    'plantsSub4': 'Bregnen i soveværelset',
    'plantsSub5': 'Fyld vandkanden',
    'doneToday': 'Send dagsordenen',
    'report': 'Skriv udkast til månedsrapporten',
    'review': 'Gennemgå designnoterne',
    'mother': 'Ring til mor',
    'plan': 'Planlæg næste kvartal',
    'idea': 'Idé: kortere ugemøde',
    'milk': 'Mælk',
    'bread': 'Rugbrød',
    'apples': 'Æbler',
    'coffee': 'Kaffebønner',
    'rice': 'Ris',
    'passport': 'Tjek rejsekortene',
    'charger': 'Pak opladere',
    'tickets': 'Print togbilletterne',
    'inbox1': 'Forny lånerkortet',
    'inbox2': 'Wi-fi i sommerhuset: spørg Jonas',
  },
};
