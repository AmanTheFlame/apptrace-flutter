---
name: apptrace-flutter-unit-testing
description: Enforces unit test and widget test coverage across all apptrace-flutter modules whenever developing new features, modifying state logic, repositories, mock matching, or fixing bugs. Use whenever writing, running, or auditing tests in apptrace-flutter.
---

# AppTrace Flutter Unit Testing Skill

Every logic, repository, formatter, mock rule matching, and crash listener change in `apptrace-flutter` **must** be accompanied by unit and widget tests in `test/`.

---

## 1. Test Verification Command

Run test suite verification with:

```bash
flutter test --no-pub
```

### Gate Requirements:
- [x] **0 Test Failures:** 100% of tests pass.
- [x] **0 Analysis Errors:** `flutter analyze --no-pub` finishes cleanly.

---

## 2. Parity Test Standards

- Unit tests must mirror test scenarios from `apptrace-android` (Mock rule matching, cURL formatting, crash listener registration, setting defaults, and retention window pruning).
