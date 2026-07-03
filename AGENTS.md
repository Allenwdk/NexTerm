# Repository Guidelines

## Project Structure & Module Organization

This project uses a lib/ directory organized by feature area:

- ` lib/main.dart ` — Application entry point.
- ` lib/app.dart ` — Top-level app widget and routing setup.
- ` lib/config/`` — Configuration files (	erminal_config.dart, 	heme.dart, common.dart).
- ` lib/core/`` and ` lib/features/`` — Shared core logic and feature modules.
- ` lib/screens/`` — App screens (` home_screen.dart `, ` 	erminal_page.dart `).
- ` lib/sessions/`` — Terminal session management (	erminal_session.dart).
- ` lib/storage/`` — Persistence layer (session_store.dart).
- ` lib/models/`` and ` lib/widgets/`` — Data models and reusable widgets.
- ` 	est/`` — Unit and widget tests (` widget_test.dart `).
- ` ssets/icons/`` — App icon assets.

## Build, Test, and Development Commands

| Command | Description |
|---|---|
| `flutter analyze` | Run static analysis with lutter_lints. |
| `flutter test` | Execute the full test suite in ` 	est/ `. |
| `flutter run` | Launch on a connected device or emulator. |
| `flutter pub get` | Fetch dependencies from ` pubspec.yaml `. |

## Coding Style & Naming Conventions

- **Language**: Dart, following the default [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines enforced by lutter_lints.
- **Naming**: Use lower\_with\_underscores for files and directories (e.g., ` 	erminal_session.dart `), PascalCase for class names, and camelCase for members.
- **Linting**: The project includes ` nalysis_options.yaml ` inheriting from package:flutter_lints/flutter.yaml. Run `flutter analyze` before committing to catch issues.

## Testing Guidelines

- Uses the built-in lutter_test framework.
- Place tests in ` 	est/ ` alongside the code they cover. Name test files as ` <target>_test.dart ` (e.g., ` widget_test.dart `).
- Run all tests with `flutter test` and target a single file with `flutter test path/to/file_test.dart`.

## Commit & Pull Request Guidelines

- Write descriptive commit messages that explain the **what** and **why**, not just the what.
- Reference related issues or feature numbers in the message body where applicable.
- For pull requests, include:
  - A clear description of changes.
  - Screenshots or screen recordings for UI modifications.
  - Steps to reproduce any bug fixes.

## Development Environment Prerequisites

- **Flutter SDK** (version ` 3.12.2 ` or later).
- An Android emulator or physical device, as the app's primary target platform.
- VS Code or Android Studio with Dart/Flutter extensions for lint feedback and hot-reload support.
