<p align="center">
  <img src="assets/branding/app_icon.png" width="96" alt="App icon">
</p>

<h1 align="center">To Do List App for Everyday</h1>

<p align="center">
  A personal to-do list built around one day at a time.<br>
  Offline-first, no account, for Android and Windows, in English, Persian and Danish.
</p>

<p align="center">
  <img src="test/goldens/today/en_day_desktop.png" width="560" alt="Today on Windows">
  &nbsp;
  <img src="test/goldens/today/fa_night_phone.png" width="190" alt="Today in Persian, dark theme">
</p>

## Features

- **Today first.** The app opens on Today, with overdue tasks, timed tasks and a progress arc for the day.
- **Fast capture.** Type `Buy milk tomorrow 5pm #home !1` and the date, time, tag and priority are filled in. It works in all three languages.
- **Organise.** Inbox, lists, folders, sections, tags, nested subtasks, priorities and smart lists.
- **Three languages.** Persian is right to left, with Persian digits and the Jalali calendar. Danish shows week numbers.
- **Native on both platforms.** Gestures on Android. Panes, keyboard shortcuts and multi-select on Windows.
- **Private.** Your data stays on your device. No network access, analytics or ads.

> **Status:** in development. Tasks, dates, quick add and reminders are done. Calendar views and backup are next.

## Reminders

Each task can have up to five reminders; a task that gets a time gets the default one (Settings → Notifications). A daily summary arrives at 08:00 when something is planned or overdue.

- **Android:** reminders are exact alarms. They fire with the app swiped away and after a reboot, and Complete and Snooze work from the notification without opening the app. If exact alarms are not allowed, reminders may arrive a few minutes late; Settings → Reminders not arriving? shows the state.
- **Windows:** reminders are handed to Windows as scheduled toasts, so they appear on time even when the app is closed or not running. Their Complete and Snooze buttons act while the app is running, also from the tray. The MSIX package registers the app as the toast handler (`toast_activator` in `pubspec.yaml`) so a button can start it; an unpackaged build cannot be started by a toast.

## Getting started

Requires Flutter 3.47 or later.

```sh
flutter pub get
flutter gen-l10n
dart run build_runner build
flutter run -d windows        # or an Android device
```

Run with demo data:

```sh
flutter run -d windows -t tool/seed_main.dart --dart-define=SEED=demo
```

Run the tests:

```sh
flutter analyze
flutter test
```

## Building a release

**Windows**

```sh
flutter build windows
dart run msix:create --store     # MSIX package for the Microsoft Store
```

**Android**: create a signing key once and keep it outside the repository:

```sh
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then add `android/key.properties`:

```properties
storeFile=/path/to/upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

```sh
flutter build appbundle
```

Never commit the keystore or `key.properties`. Both are in `.gitignore`.

## Where data is stored

- **Windows:** `%APPDATA%\6arshid\To Do List App for Everyday\everyday_todo.sqlite`
- **Android:** the app's private storage, removed when the app is uninstalled

## Project structure

```
lib/app/        app widget, router, adaptive shell
lib/core/       database, design tokens, localisation, platform services
lib/features/   one folder per feature: domain, data, application, presentation
tool/           demo-data seeder and asset scripts
```

Design decisions are recorded in [docs/DECISIONS.md](docs/DECISIONS.md).

## Credits

Made by **6arshid**: [info@6arshid.com](mailto:info@6arshid.com) · [www.6arshid.com](https://www.6arshid.com)

© 2026 6arshid. All rights reserved.
