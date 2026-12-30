---
name: apptrace-flutter-release-and-git
description: Enforces Conventional Commit formatting, Flutter test verification, Git tag publishing (0.0.1 / X.Y.Z), pubspec versioning, and GitHub release workflow standards across apptrace-flutter. Use whenever committing code, tagging releases, or publishing apptrace-flutter updates to GitHub/pub.dev.
---

# AppTrace Flutter Release & Git Workflow Skill

Every Git commit, release tag, and GitHub publish in `apptrace-flutter` **must** follow this verification and release protocol:

---

## 1. Pre-Commit Verification Protocol

```bash
flutter analyze --no-pub && flutter test --no-pub
```

---

## 2. Release & Tagging

1. Update `pubspec.yaml` version string (`version: 0.0.1`).
2. Tag release using `X.Y.Z` (e.g. `0.0.1`):
   ```bash
   git tag -a 0.0.1 -m "Release 0.0.1 - <summary of changes>"
   ```
3. Push commits and tags to GitHub:
   ```bash
   git push origin main --tags
   ```
4. Publish GitHub Release via `gh`:
   ```bash
   GH_TOKEN="$(security find-internet-password -s github.com -g 2>&1 | grep '^password:' | cut -d'"' -f2)" \
     /opt/homebrew/bin/gh release create 0.0.1 \
     --repo AmanTheFlame/apptrace-flutter \
     --title "0.0.1" \
     --notes-file "release_notes.md"
   ```
