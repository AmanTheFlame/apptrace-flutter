---
name: apptrace-flutter-screen-architecture
description: Enforces MVI/Notifier state management, Riverpod providers, clean layer separation (Domain, Data, Feature, Core), 100% UI and business logic parity with apptrace-android, bilingual l10n (en & bn), zero warnings, clean top-level imports, and SDK host-compatibility standards (explicit Locale.US, safe list keys, defensive callbacks) across apptrace-flutter. Use whenever creating, refactoring, or reviewing any screen or feature module architecture in apptrace-flutter.
---

# AppTrace Flutter Screen & Feature Architecture Skill

Every screen and feature module in `apptrace-flutter` **must** follow clean architecture and Riverpod state management standards:

---

## 1. Clean Layer Structure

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

## 2. Riverpod State Management Standard

- **State Immutability:** State objects must be immutable and copyable via `copyWith()`.
- **Notifier Scope:** Use `Notifier` or `StateNotifier` for feature state logic.
- **Provider Injection:** Keep UI widgets lightweight (`ConsumerWidget` or `ConsumerStatefulWidget`) and delegate all side-effects and state updates to Riverpod notifiers.

---

## 3. SDK Host-Compatibility & Binary Stability Standards (Mandatory)

Because AppTrace is distributed as an open-source on-device debug SDK integrated into diverse third-party host applications, it **must** strictly guarantee 100% binary stability and runtime compatibility across all Flutter/Dart runtimes:

1. **Explicit `Locale.US` for String Operations (Stdlib Compatibility)**:
   - **Mandatory:** Always pass `Locale.US` or `locale = Locale.US` to `uppercase()` and `lowercase()` methods (`str.uppercase(Locale.US)`).
   - **Reason:** Parameterless `uppercase()` and `lowercase()` were introduced in Kotlin 1.5. Passing explicit `Locale.US` ensures 100% backward compatibility.

2. **Index-Guarded Unique Keys for Lists**:
   - **Mandatory:** In `ListView.builder` and `SliverList`, keys must **always** be unique and index-guarded (`key: ValueKey('${item.id}_$index')`).
   - **Reason:** Prevents duplicate key crashes when host apps generate duplicate item IDs.

3. **Defensive Callback Execution**:
   - **Mandatory:** Wrap all host-registered callbacks (such as `AppTraceCrashListener`) inside defensive `try-catch` blocks.
   - **Reason:** Ensures an unhandled exception inside host-land callback code can never crash the host process or break AppTrace telemetry.

4. **Null-Safe Collection Access**:
   - **Mandatory:** Use `.firstOrNull()` or null-guards instead of `.first()` on items or groups (`if (group.items.isEmpty) return const SizedBox.shrink()`).
   - **Reason:** Prevents `StateError: No element` crashes if an empty group is evaluated during state updates.

---

## 4. Bilingual Localization & Formatting

- Support both English (`en`) and Bangla (`bn`) l10n strings using `AppTraceStrings`.
- Shared formatting functions must live under `lib/src/core/common/format/`.
