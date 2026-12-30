---
name: apptrace-android-to-flutter-sync
description: Keeps apptrace-flutter in exact 1:1 UI, architecture, business logic, feature set, and test parity with apptrace-android (the single source of truth) while following Flutter best practices. Use whenever any UI, MVI, domain, repository, mock, DB, settings, crash listener, dynamic island, empty state, bottom sheet, or behavior change is made in apptrace-android, or when asked to sync/port Android changes to Flutter.
---

# AppTrace Android → Flutter Sync & Parity Skill

`apptrace-android` (`/Users/amanullah/AndroidStudioProjects/apptrace-android`) is the **single source of truth** for UI, design tokens, reusable components, navigation rules, business logic, public APIs, and tests.

`apptrace-flutter` (`/Users/amanullah/AndroidStudioProjects/apptrace-flutter`) must maintain **exact 1:1 parity** with `apptrace-android` across all screens, state, features, and public APIs while adhering strictly to **Flutter & Dart best practices** (Riverpod, Material 3, clean layer separation, standalone widgets, strong typing, and 100% test coverage).

---

## 1. Architecture & Layer Mapping

| Layer / Feature | `apptrace-android` | `apptrace-flutter` |
|---|---|---|
| State management | `ViewModel` / `StateFlow` / `MviStore` | `flutter_riverpod` (`NotifierProvider`, `StateNotifier`) |
| Core config, l10n, formatters | `:core:common` | `lib/src/core/common` |
| Network interception | `:core:network` (OkHttp) | `lib/src/core/network` (Dio / `http` / `HttpOverrides`) |
| Design system & shared widgets | `:core:ui` | `lib/src/core/ui` |
| Domain entities & interfaces | `:domain` | `lib/src/domain` |
| Persistence & repositories | `:data` | `lib/src/data` |
| Crash Listener API | `AppTraceCrashListener` / `setOnCrashListener` | `AppTraceCrashListener` / `setOnCrashListener` |
| Dynamic Island Settings | `dynamicIslandEnabled` (default `false`) | `dynamicIslandEnabled` (default `false`) |
| Activity / Feed tab | `:interfaces:classic:classic-feed` & `:interfaces:simple:simple-feed` | `lib/src/feature/feed` |
| Mocks tab & editor | `:interfaces:classic:classic-mock` & `:interfaces:simple:simple-mock` | `lib/src/feature/mock` |
| DB & Preferences tab + detail | `:interfaces:classic:classic-db` & `:interfaces:simple:simple-db` | `lib/src/feature/db` |
| Network & Event detail screens | `:interfaces:classic:classic-detail` & `:interfaces:simple:simple-detail` | `lib/src/feature/detail` |
| Settings tab | `:interfaces:classic:classic-settings` & `:interfaces:simple:simple-settings` | `lib/src/feature/settings` |
| Sample app | `:sample` | `sample/` |

---

## 2. Reusable UI, Behavior & Crash-Safety Rules

1. **Design Tokens (`AppTracePalette`):**
   - Matching Light/Dark/System theme tokens, HTTP status badge colors, spacing, corner radii, and monospace typography.
2. **Crash Listener API (`AppTraceCrashListener`):**
   - Both Android and Flutter expose `setOnCrashListener` to host applications to receive live crash events and stack traces.
   - Callbacks must be wrapped in `try-catch` / `runCatching` so host exceptions inside callbacks never disrupt AppTrace logging or process exception handlers.
3. **Dynamic Island Overlay:**
   - Default `dynamicIslandEnabled = false` across both Android and Flutter.
4. **Empty States & Group Cards:**
   - **Always** use `CommonEmptyState` on every empty screen or empty list.
   - List keys in `ListView.builder` / `SliverList` must be 100% crash-safe against duplicate keys (`key: ValueKey('${group.key}_$index')`).
   - Group item access must be null-safe (`group.items.isEmpty ? return const SizedBox.shrink() : ...`).
5. **Search Query Behavior:**
   - Auto-focus text fields when shown.
   - **Always clear search query** when search box is hidden or when switching tabs.
6. **Back Navigation & State Persistence:**
   - Persist tab selection and state in Riverpod / stores across sub-route navigations.

---

## 3. Sync Protocol Workflow

1. **Diff Inspection:** Inspect recent commits/changes in `apptrace-android` (`git diff` / `git log`).
2. **Flutter Mirroring:** Implement matching logic, state, model fields, and UI widgets in `apptrace-flutter`.
3. **Flutter Verification & Tests:**
   Run in `apptrace-flutter`:
   ```bash
   flutter analyze && flutter test
   ```
4. **Git & Tag Sync:** Keep release tags (`0.0.1`, `vX.Y.Z`) synchronized between repositories.
