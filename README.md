# Visit Notes 2.0

Public office Visit Notes — a clean starter Android application built with **Flutter**, **Dart**, and **Material 3**, featuring a premium **navy blue, white, and teal theme** and smooth navigation.

## Highlights

- **Clean Project Structure:** Organized by `core/`, `models/`, `routes/`, `services/`, `widgets/`, and feature-grouped `screens/`.
- **Navy Blue, White & Teal Material 3 Theme:** Deep navy (`#0B1F3A`), crisp pure white (`#FFFFFF`), and vibrant teal (`#0D9488`) accents with soft shadows, rounded cards, modern typography hierarchy, and a Dark Navy Mode toggle in Settings.
- **Navigation Shell:** 4-tab Material 3 `NavigationBar` (**Home**, **Notes**, **Schedule**, **Settings**) using `IndexedStack` plus named routes for **Note Details** and **Create Note**.
- **Interactive Starter Data:** In-memory `VisitNotesService` (`ChangeNotifier`) supporting creating notes, searching, filtering by status, toggling completion, and deleting notes.

## Project Structure

```text
visit_notes_2/
├── android/                        # Android Gradle (Kotlin DSL), manifests & icons
├── lib/
│   ├── core/
│   │   ├── constants/
│   │   │   └── app_constants.dart
│   │   └── theme/
│   │       ├── app_colors.dart
│   │       └── app_theme.dart
│   ├── models/
│   │   └── visit_note.dart
│   ├── routes/
│   │   └── app_routes.dart
│   ├── screens/
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── notes/
│   │   │   ├── create_note_screen.dart
│   │   │   ├── note_detail_screen.dart
│   │   │   └── notes_list_screen.dart
│   │   ├── schedule/
│   │   │   └── schedule_screen.dart
│   │   ├── settings/
│   │   │   └── settings_screen.dart
│   │   └── app_shell.dart
│   ├── services/
│   │   └── visit_notes_service.dart
│   ├── widgets/
│   │   ├── empty_state_view.dart
│   │   ├── section_header.dart
│   │   ├── stat_summary_card.dart
│   │   ├── status_badge.dart
│   │   └── visit_note_card.dart
│   ├── app.dart
│   └── main.dart
├── test/
│   └── widget_test.dart
├── analysis_options.yaml
└── pubspec.yaml
```

## Getting Started

> **Note:** This project follows the same Flutter/Dart SDK configuration found in the workspace templates (`sdk: ^3.14.3` and `material_ui: ^1.14.0`). If you run it on an older Flutter SDK, replace `material_ui` imports with `package:flutter/material.dart` and remove the `material_ui` dependency from `pubspec.yaml`.

```bash
cd visit_notes_2
flutter pub get
flutter analyze
flutter test
flutter run
```
