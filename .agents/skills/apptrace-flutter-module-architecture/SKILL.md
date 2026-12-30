---
name: apptrace-flutter-module-architecture
description: Enforces Clean Architecture layer separation, Riverpod provider structure, 100% parity with apptrace-android, SDK integration and conflict prevention rules, and clean Dart package structure across apptrace-flutter. Use whenever creating a new package or structuring Clean Architecture layers in apptrace-flutter.
---

# AppTrace Flutter Module Architecture & Conflict Prevention Skill

Every package and feature in `apptrace-flutter` **must** adhere to Clean Architecture, Riverpod Provider, and SDK Conflict Prevention standards:

---

## 1. Clean Architecture Structure

```
lib/src/
├── core/
│   ├── common/       # Config, formatters, l10n strings, MVI intents/states
│   ├── network/      # Dio & Http adapters, cURL parser, overrides
│   └── ui/           # Palette, design tokens, reusable widgets (Scaffold, EmptyState, BottomSheet)
├── data/             # Encrypted storage, repositories, scanners, notification service
├── domain/           # Models (NetworkLog, TraceEvent, AppTraceSettings), use cases, listener interfaces
└── feature/          # Feature screens (Feed, Mock, DB, Detail, Settings, Lock, DevTools)
```

---

## 2. SDK Integration & Host Conflict Prevention Standards (Mandatory)

Because `apptrace-flutter` is an open-source library integrated into host applications, it **must** prevent all resource, asset, and runtime conflicts:

1. **Asset & Asset Key Prefixing**:
   - **Rule**: Every asset, string key, channel ID, and preference key used by `apptrace-flutter` **must** be prefixed with `apptrace_` (e.g., `apptrace_settings`, `apptrace_channel_inspection`).
   - **Reason**: Prevents asset or preference key collisions with host application resources.

2. **Isolated Navigation & Overlay Scope**:
   - **Rule**: In-app overlay and floating bubble launchers must use an isolated `GlobalKey<NavigatorState>` or isolated Overlay entry.
   - **Reason**: Prevents altering or hijacking the host application's primary route navigation stack.

3. **Explicit `Locale.US` for String Operations**:
   - **Rule**: Always pass `Locale.US` or `locale = Locale.US` to `uppercase()` / `lowercase()` methods (`str.uppercase(Locale.US)`).

4. **Index-Guarded Unique Keys for Lists**:
   - **Rule**: In `ListView.builder` and `SliverList`, keys must **always** be unique and index-guarded (`key: ValueKey('${item.id}_$index')`).

5. **Defensive Callback Execution**:
   - **Rule**: Wrap all host callbacks (such as `AppTraceCrashListener`) in `try-catch` blocks.
