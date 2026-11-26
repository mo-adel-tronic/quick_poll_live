## Summary

<!-- Describe what this Pull Request implements or fixes, and why it is needed. -->

- **Step / Feature:** `step-XX` / `<feature-name>`
- **Key Changes:**
  - ...

---

## Linked Issue

Closes #

---

## Clean Architecture Layer Checklist

Check all layers touched by this PR and confirm architectural rules in `GEMINI.md` are respected:

- [ ] **Core:** Errors, network, DI (`sl`), theme, or responsive utilities updated cleanly
- [ ] **Data Layer:** Models, DataSources, and Repository implementations catch exceptions and return `Either<Failure, T>`
- [ ] **Domain Layer:** Entities, Repository contracts, and UseCases are 100% pure Dart (ZERO imports from Flutter UI, Dio, or Firebase)
- [ ] **Presentation — BLoC:** Events and States extend `Equatable`; registered via `get_it` (`registerFactory`)
- [ ] **Presentation — UI:** Handles Loading (Shimmer/skeleton), Error (with Retry), Empty state, and Responsive layout (`core/utils/responsive.dart`)
- [ ] **Tests:** Unit, BLoC, and/or Widget tests added or updated
- [ ] **Documentation:** `README.md` updated in Arabic with the matching `## الخطوة XX` section

---

## Screenshots / Screen Recordings

<!-- Attach UI screenshots or recordings when Presentation changes are included. Remove unused rows if N/A. -->

| Mobile (`< 600px`) | Tablet (`600–1023px`) | Desktop (`>= 1024px`) |
| :---: | :---: | :---: |
| _Add screenshot or N/A_ | _Add screenshot or N/A_ | _Add screenshot or N/A_ |

---

## Pre-Merge Quality Checks

- [ ] `dart format --output=none --set-exit-if-changed .` passed
- [ ] `flutter analyze` passed with zero issues
- [ ] `flutter test` passed
- [ ] Commit messages follow Conventional Commits: `<type>(step-XX): <short description>`
