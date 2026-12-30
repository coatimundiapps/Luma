<img src="assets/icon.svg" width="72" height="72" alt="Luma icon">

# Luma

**A modern calendar for Deepin.**

[English](README.md) | [简体中文](README.zh-CN.md)

Luma is a clean, fast calendar application for Deepin 25 and Treeland
(Wayland). It is written in Python with Qt 6 (PyQt6) and uses the Deepin
"chameleon" style, so it blends into the desktop theme, accent color and
dark mode.

It works with CalDAV servers (Google, Infomaniak and others), subscribes
to ICS feeds, manages events and tasks, and sends reminders.

## Screenshots

<p align="center">
  <img src="screenshots/01-today.png" width="49%" alt="Today">
  <img src="screenshots/02-month.png" width="49%" alt="Month">
  <br>
  <img src="screenshots/03-week.png" width="49%" alt="Week">
  <img src="screenshots/04-tasks.png" width="49%" alt="Tasks">
  <br>
  <img src="screenshots/05-settings.png" width="49%" alt="Settings">
</p>

## Features

### Views

- **Today** — a dashboard with the events of the day, the tasks of the
  day, overdue tasks and the week, in four cards.
- **Month** — the classic month grid, with event pills.
- **Week** and **Day** — the hours and the events, with drag and drop.
- **Agenda** — the next events in a readable list.
- **Tasks** — CalDAV tasks (VTODO), grouped by date: overdue, today,
  tomorrow, next 7 days, later, no date and done.

### Events and tasks

- Create, edit, duplicate and delete events and tasks.
- Repeating series (daily, weekly, monthly, yearly, exceptions and
  modified occurrences).
- Categories, priorities, reminders, all-day events and multi-day events.
- Task due dates with an optional time, set with two counters.
- Sub-tasks under their parent task.
- Check a task straight from the list or from the Today page.
- Offline changes go to the server on the next sync.
- Edit conflicts keep the server version and save a local copy.
- `Ctrl+Z` brings back the last deleted task.

### Quick add

- Type a phrase such as "Lunch tomorrow 12h" and Luma creates the event,
  with a preview and a calendar choice.
- `Ctrl+Alt+N` opens quick add from the main window.

### Synchronization

- CalDAV accounts, with calendars and categories.
- ICS subscriptions by URL.
- Sync period in days (past and future), background sync and a sync
  interval.
- Passwords in the system keyring through `secret-tool`, with a private
  file fallback (`0600`).
- Daily backup of the config and caches, with the last three copies kept.

### Reminders

- Reminders 5, 10 or 15 minutes before an event.
- Task reminders at the due time.
- Snooze for 5, 10, 15 or 30 minutes.
- Morning summary of the events and tasks of the day.
- Switches to turn calendar and task notifications on or off.
- Click "Open" on a notification to bring Luma to the front, or to start
  it when the window is closed.
- The reminder service starts with the session.

### Interface

- Six themes: auto, light, dark, Coati, Pro and Glass. Glass uses real
  background blur on X11 (KWin) and on Treeland (DTK).
- Follows the system font and the system font size. The size can also be
  chosen in pixels in the settings.
- Calendar scale setting (100, 90, 80 or 70 % of the text size).
- Compact six-week mini calendar in the sidebar.
- Two-column Settings page with an appearance gallery.
- Search that ignores accents.
- Eight languages: English, French, Spanish, German, Japanese,
  Portuguese, Thai and Chinese.
- `luma://` links to open a day, today, or to snooze a reminder.
- One instance only: a second launch sends its request to the open window.

### Deepin dock widget

Luma ships a dock widget for `dde-shell` (Deepin 25). It shows a Luma
clock, a month calendar and the next events. See
[`dock-plugin/README.md`](dock-plugin/README.md) for details.

## Installation

### Install the .deb package

Build the package:

```bash
./build_deb.sh
```

Install it:

```bash
sudo dpkg -i coati-luma_*.deb
sudo apt install -f
```

The package depends on:

- `python3-pyqt6`, `python3-pyqt6.qtsvg`
- `dde-qt6integration`, `qt6-wayland`
- `python3-lxml`, `python3-requests`, `python3-vobject`
- `python3-tz`, `python3-tzlocal`
- `libnotify-bin`, `xdg-utils`

Recommended: `libsecret-tools` (keyring) and `desktop-file-utils`.

### Run from source

```bash
PYTHONPATH=src python3 src/main.py
```

The CalDAV libraries (`caldav`, `icalendar`, `dateutil`, `pytz`,
`recurring_ical_events`, `x_wr_timezone`) are bundled in `vendor/`, so no
extra Python package is needed for them.

## Tests

Run all checks (syntax, unit tests, Qt style sheet, packaging rules):

```bash
./check.sh
```

Or run the unit tests directly:

```bash
QT_QPA_PLATFORM=offscreen PYTHONPATH=src python3 -m unittest discover -s src/tests -p 'test_*.py'
```

## Project layout

```
src/          Application source (Qt 6 / PyQt6)
src/ui/       Widgets, helpers and themes (QSS)
src/modules/  Fonts, icons, Deepin integration and other modules
src/data/     Desktop file and images
assets/       Sidebar SVG icons
po/           Translation sources
vendor/       Bundled Python libraries
dock-plugin/  Deepin dock widget (dde-shell, QML)
debian/       Debian packaging
screenshots/  README screenshots
build_deb.sh  Build the .deb package
check.sh      Checks before a build
changelog-GITHUB.txt  Release notes
```

## Links

- Website: https://coatimundi.app/luma
- Changelog: [`changelog-GITHUB.txt`](changelog-GITHUB.txt)
- Dock widget: [`dock-plugin/README.md`](dock-plugin/README.md)
