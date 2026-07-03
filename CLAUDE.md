# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Nexterm** is a Flutter terminal emulator app for Android (`com.allenwdk.nexterm`). It renders a VT100-compatible terminal via the `xterm` package and spawns a POSIX shell process (`sh`/`bash`) as the backend. Features include session management (create, rename, pin, delete), Material 3 theming (Dracula dark / Termux green), virtual keyboard bar (ESC, TAB, CLS, INT, backspace), and font size adjustment.

## Automation Rules

After **every** code modification or fix, in order:

1. **Sync version number** — bump `version` in `pubspec.yaml`. Bug fixes → patch increment (e.g., `1.0.1+2`). New features → minor increment (e.g., `1.1.0+3`).
2. **Build APK** — run `flutter build apk --release` to produce a release candidate (`build/app/outputs/flutter-apk/app-release.apk`).
3. **Re-run `/init` after meaningful changes** — if the file structure, architecture, or key patterns changed (new files added/removed, major refactors), invoke the `init` skill to refresh CLAUDE.md:

```
/init
```

> **Important:** If `/init` removes this automation section afterward, re-add it. The section lives between "Project Overview" and "Commands".

## Commands

```bash
# Run the app on connected device/emulator
flutter run

# Run on specific platform
flutter run -d android          # Android device
flutter run -d windows          # Windows desktop (for dev)

# Analyze code
flutter analyze

# Run tests
flutter test                    # All tests
flutter test test/widget_test.dart   # Single test file

# Build APK
flutter build apk --release

# Lint check (via lints package)
dart analyze
```

## Code Architecture

```
lib/
├── main.dart                  # Entry point → runApp(NextermApp)
├── app.dart                   # NextermApp root StatefulWidget — manages global state: theme, font size, session history, SharedPreferences persistence
│
├── core/
│   ├── config/common.dart     # AppConstants — shell paths, font bounds, color arrays (Dracula/Termux/Nord), preferred font families
│   ├── config/theme.dart      # NextermTheme — Material 3 ColorScheme presets (draculaDark, draculaLight, termux), TerminalFontConfig, ColorSchemeType enum
│   └── config/terminal_config.dart  # TerminalConfig model — shell path/args, fontSize, lineHeight, boldIsBright, colorScheme; toJson/fromJson/copyWith
│
├── features/
│   ├── sessions/
│   │   ├── models/terminal_session.dart    # TerminalSession model — sessionId, label, isPinned, colorIndex, shellPath, fontSize, colorSchemeKey; toJson/fromJson/copyWith
│   │   └── session_store.dart              # SessionStore singleton — CRUD via SharedPreferences+JSON, sorting (pinned→updatedAt desc), trimToLimit
│   └── terminal/
│       └── pages/terminal_page.dart        # TerminalPage — xterm Terminal/TerminalView + Process shell backend, virtual keyboard bar, select&copy, font size dialog, theme picker
│
└── screens/
    └── home_screen.dart                # HomeScreen — session list with empty state, floating action button (New Session), long-press menu (rename/pin/delete), settings bottom sheet
```

### Key Patterns

- **State management**: No BLoC/Riverpod — all state lives in `NextermApp` (`app.dart`) as StatefulWidget `setState`. Children trigger callbacks to push state up.
- **Persistence**: `SharedPreferences` + JSON encoding for sessions list and global settings (theme key, font size, line height). Keys are prefixed with `nexterm_`.
- **Terminal backend**: Spawns `/system/bin/sh` or `/system/bin/bash` via `Process.start()`. Pipes stdout/stderr → `_terminal.write()`, pipes user input (`onOutput`) → process stdin.
- **Theming**: `NextermApp` holds `_currentTheme` string, maps to a `ColorScheme.dark` in `_selectColorScheme()`. Two palettes: Dracula dark (purple) and Termux green.
- **Session lifecycle**: Create → add to list → save → push `TerminalPage` route → session persists across app restart via SharedPreferences.

### Dependencies

| Package | Purpose |
|---------|---------|
| `xterm` ^4.0.0 | VT100 terminal rendering (Terminal, TerminalView, TerminalController, TerminalKey) |
| `shared_preferences` ^2.5.3 | Persistent key-value storage |
| `go_router` ^16.2.0 | Declared but **not yet used** — no routing defined |
| `file_picker` ^10.1.4 | Declared but not yet wired up |

### Areas Pending Implementation

- Settings bottom sheet in `HomeScreen`: theme dropdown and font size +/- buttons have empty callbacks (`TODO: 保存全局主题偏好`).
- Terminal page theme picker and font size slider are stub UI (no actual value changes applied).
- `go_router` dependency declared but no routes configured.
- Session loading from JSON only stores an ID — full session restore is not implemented.
- Single widget test (`widget_test.dart`) only verifies `MaterialApp` renders.
