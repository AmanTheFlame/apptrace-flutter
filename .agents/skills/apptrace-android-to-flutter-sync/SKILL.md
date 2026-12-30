---
name: apptrace-android-to-flutter-sync
description: Sync skill referencing apptrace-android as the single source of truth for UI, business logic, feature set, and skills. Use whenever syncing/porting changes from Android to Flutter.
---

# AppTrace Android → Flutter Master Sync Skill

`apptrace-android` (`/Users/amanullah/AndroidStudioProjects/apptrace-android`) is the **single source of truth** for all UI, design tokens, components, navigation rules, business logic, public APIs, tests, and skills.

---

## 1. Core Synchronization Responsibilities

Whenever any feature, UI component, architecture pattern, bug fix, or skill is updated in `apptrace-android`, this skill mandates:

1. **Code & UI Parity Sync:**
   - Mirror each Android change in `apptrace-flutter` (`/Users/amanullah/AndroidStudioProjects/apptrace-flutter`) using Flutter & Dart best practices (Riverpod, Material 3, clean layer separation, 100% test coverage).
2. **Skills Parity Sync:**
   - Update and mirror the corresponding Flutter skills inside `apptrace-flutter/.agents/skills/`:
     - `apptrace-flutter-ui-widgets`
     - `apptrace-flutter-screen-architecture`
     - `apptrace-flutter-module-architecture`
     - `apptrace-flutter-unit-testing`
     - `apptrace-flutter-release-and-git`
3. **Flutter Agent Guidance:**
   - When an AI agent works inside `apptrace-flutter`, it uses the Flutter skills located in `apptrace-flutter/.agents/skills/` and treats `apptrace-android` as the authoritative source of truth.

---

## 2. Architecture & Layer Mapping

| Layer / Feature | `apptrace-android` (Source of Truth) | `apptrace-flutter` |
|---|---|---|
| State management | `ViewModel` / `StateFlow` / `MviStore` | `flutter_riverpod` (`NotifierProvider`, `StateNotifier`) |
| Core config, l10n, formatters | `:core:common` | `lib/src/core/common` |
| Network interception | `:core:network` (OkHttp) | `lib/src/core/network` (Dio / `http` / `HttpOverrides`) |
| Design system & shared widgets | `:core:ui` | `lib/src/core/ui` |
| Domain entities & interfaces | `:domain` | `lib/src/domain` |
| Persistence & repositories | `:data` | `lib/src/data` |
| Crash Listener API | `AppTraceCrashListener` / `setOnCrashListener` | `AppTraceCrashListener` / `setOnCrashListener` |
| Dynamic Island Settings | `dynamicIslandEnabled` (default `false`) | `dynamicIslandEnabled` (default `false`) |
| Activity / Feed tab | `:interfaces:classic:classic-feed` | `lib/src/feature/feed` |
| Mocks tab & editor | `:interfaces:classic:classic-mock` | `lib/src/feature/mock` |
| DB & Preferences tab + detail | `:interfaces:classic:classic-db` | `lib/src/feature/db` |
| Network & Event detail screens | `:interfaces:classic:classic-detail` | `lib/src/feature/detail` |
| Settings tab | `:interfaces:classic:classic-settings` | `lib/src/feature/settings` |
| Sample app | `:sample` | `sample/` |

---

## 3. SDK Host-Compatibility & Quality Rules

1. **Design Tokens (`AppTracePalette`):** Same Light/Dark/System theme tokens, HTTP status colors, corner radii, spacing, and monospace typography.
2. **Explicit `Locale.US` for String Conversions:** Always pass `Locale.US` to `uppercase()` and `lowercase()` across both Android and Flutter.
3. **Crash Listener API:** Expose `setOnCrashListener` in both SDKs with protective `try-catch` / `runCatching` wrappers around host callbacks.
4. **Dynamic Island:** Default `dynamicIslandEnabled = false` across both SDKs.
5. **Crash-Safe Lists:** Unique, index-guarded keys for all dynamic lists (`key: ValueKey('${item.id}_$index')`).
6. **Search Field Query:** Clear search query when search box is hidden or when switching tabs.
7. **Back Navigation & State:** Persist active tab selection and expansion states in Riverpod / state stores.

---

## 8. Execution Protocol

1. **Inspect Android Change:** Inspect commits and diffs in `apptrace-android`.
2. **Sync Flutter Code:** Implement 1:1 matching logic and UI in `apptrace-flutter`.
3. **Sync Flutter Skills:** Update skill files in `apptrace-flutter/.agents/skills/`.
4. **Verify Flutter:**
   ```bash
   cd /Users/amanullah/AndroidStudioProjects/apptrace-flutter
   flutter analyze && flutter test
   ```
5. **Commit & Push:** Commit and push both `apptrace-android` and `apptrace-flutter` repositories.
