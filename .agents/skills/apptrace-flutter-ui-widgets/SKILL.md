---
name: apptrace-flutter-ui-widgets
description: Enforces standalone UI widget decomposition, Material 3 compliance, AppTracePalette usage, null-safe list rendering, zero warnings, and clean widget structure across apptrace-flutter. Use whenever creating, editing, refactoring, or reviewing any Flutter UI widget in apptrace-flutter.
---

# AppTrace Flutter UI Widgets Skill

All Flutter widgets in `apptrace-flutter` **must** adhere to the following design system and widget decomposition rules:

---

## 1. Widget Decomposition & Readability

- Keep widgets small, focused, and composable.
- Extract complex sub-trees into standalone `StatelessWidget` or `ConsumerWidget` classes.
- Use `AppTracePalette` for theme-aware colors (light, dark, and system luminance adjustments).

---

## 2. List Safety & Null-Checking

- **ListView Keys:** Always provide unique, crash-safe keys when constructing `ListView.builder` or `SliverList` (`key: ValueKey('${item.id}_$index')`).
- **Grouped Lists:** Ensure empty group lists are handled safely (`if (group.items.isEmpty) return const SizedBox.shrink();`).

---

## 3. Theme & Material 3 Compliance

- Support Material 3 visual styling, smooth radii, monospace fonts for technical data (endpoints, status codes, timestamps), and high-contrast typography.
