# FocusTask — Flutter To-Do & Productivity App

A modern, offline-first personal task manager and productivity app built with **Flutter** and **Material 3**. Designed for daily planning, recurring habits, deep focus sessions, and progress tracking — with live **English** and **Turkish** localization.

## Features

- **Task Management**: Create, edit, prioritize (`Low`, `Medium`, `High`), categorize (`General`, `Work`, `Personal`, `Shopping`, `Health`), and organize tasks with subtasks and undoable deletion.
- **Recurring Tasks**: Schedule tasks to repeat daily, on weekdays, weekly, or monthly — completing a recurring task automatically spawns the next occurrence.
- **Calendar View**: Browse tasks by date with an interactive monthly calendar and quick task creation for any selected day.
- **Focus Mode (Pomodoro Timer)**: Built-in focus timer linked to your tasks that tracks completed focus sessions and total focus minutes.
- **Insights & Productivity Stats**: Track your current streak, completion rates, and 7-day activity overview.
- **Smart Reminders & Home Widget**: Local scheduled notifications (`flutter_local_notifications` + `timezone`) with customizable reminder offsets and Android home screen widget support.
- **Personalization**:
  - Light, Dark, and System theme modes
  - Multiple accent color palettes
  - Live language switching (**English** / **Türkçe**) with persistent preferences (`shared_preferences`)

## Project Structure

```text
lib/
├── l10n/          # Localization (EN / TR)
├── models/        # Data models (TodoItem, AppSettings, AccentPalette, ProductivityStats)
├── screens/       # Home, Calendar, Focus, Insights, Settings, Language screens
├── services/      # Local storage, notifications, and home widget services
├── state/         # AppController (ChangeNotifier-based state management)
├── theme/         # Material 3 light & dark themes with dynamic accent palettes
├── utils/         # Date formatting and helper utilities
├── widgets/       # Reusable UI components (TaskCard, HeroProgressCard, TaskEditorSheet, etc.)
└── main.dart      # App entry point and navigation shell
```

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK `^3.14.0`)
- Android Studio / Xcode / VS Code for running on a device or emulator

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/<your-username>/focustask-flutter.git
cd focustask-flutter

# 2. Install dependencies
flutter pub get

# 3. Run on a connected device
flutter run
```

### Running Tests

```bash
flutter analyze
flutter test
```

## Tech Stack

- **Framework**: Flutter (Material 3)
- **State Management**: `ChangeNotifier` / `ListenableBuilder`
- **Persistence**: `shared_preferences`
- **Notifications**: `flutter_local_notifications`, `timezone`
- **Localization**: Custom `AppLocalizations` (`en`, `tr`)

## License

This project is open source and available under the [MIT License](LICENSE).
