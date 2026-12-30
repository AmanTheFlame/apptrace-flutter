---
name: apptrace-flutter-screen-architecture
description: Enforces MVI/Notifier state management, Riverpod providers, clean layer separation (Domain, Data, Feature, Core), 100% UI and business logic parity with apptrace-android, bilingual l10n (en & bn), zero warnings, and clean top-level imports across apptrace-flutter. Use whenever creating, refactoring, or reviewing any screen or feature module architecture in apptrace-flutter.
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

## 3. Bilingual Localization & Formatting

- Support both English (`en`) and Bangla (`bn`) l10n strings using `AppTraceStrings`.
- Shared formatting functions must live under `lib/src/core/common/format/`.
