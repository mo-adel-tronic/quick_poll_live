# GEMINI.md — Engineering Rules & Architecture Constitution

This repository (`flutter_clean_starter`) is the official Clean Architecture starter template for our Flutter training track. **Every AI agent and developer working on projects built from this template MUST strictly obey all rules below without exception.**

---

## 1. Strict Clean Architecture (Feature-First)

Every feature MUST be organized under `lib/features/<feature_name>/` with three strictly isolated layers:

```text
lib/
├── core/
│   ├── di/
│   ├── error/
│   ├── network/
│   ├── theme/
│   ├── usecases/
│   └── utils/
└── features/
    └── <feature_name>/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        ├── domain/
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        └── presentation/
            ├── bloc/
            ├── pages/
            └── widgets/
```

### Layer Isolation Contract
- **Domain Layer (`domain/`):**
  - MUST be **100% pure Dart**.
  - **ZERO imports** from `package:flutter/...`, `package:dio/...`, `package:firebase_...`, or any external UI/networking/database framework.
  - Contains only `entities/`, abstract `repositories/`, and `usecases/` (extending `UseCase` or `StreamUseCase` from `lib/core/usecases/usecase.dart`).
- **Data Layer (`data/`):**
  - Implements domain repository contracts.
  - Handles DTO/JSON parsing inside `models/` (which extend or map cleanly to domain entities).
  - Catches low-level `Exceptions` (`ServerException`, `CacheException`, `RealtimeException`) and translates them into domain `Failures` wrapped in `Either<Failure, T>`.
- **Presentation Layer (`presentation/`):**
  - Depends ONLY on `domain/` (UseCases & Entities) and `core/`.
  - NEVER calls `DioClient`, DataSources, or Firebase directly from UI widgets or BLoCs.

---

## 2. State Management & Dependency Injection

- **State Management:** Use `flutter_bloc` + `equatable` for all feature state management.
  - All BLoC/Cubit states and events MUST extend `Equatable` and remain immutable.
  - Keep business logic inside Domain UseCases and BLoCs — keep widgets thin and declarative.
- **Dependency Injection:** Use `get_it` via the central service locator `sl` in `lib/core/di/injection_container.dart`.
  - Register BLoCs / Cubits using `sl.registerFactory(...)`.
  - Register UseCases, Repositories, DataSources, and Core clients using `sl.registerLazySingleton(...)`.
  - Never instantiate repositories, use cases, or network clients directly inside UI widgets.

---

## 3. Mandatory UI States & Responsive Layouts

Every feature screen MUST explicitly handle all four UI states and adapt across screen sizes:

1. **Loading State:** Display a **Shimmer / Skeleton** placeholder (avoid bare unstyled screens).
2. **Error State:** Display a clear, user-friendly error message with an actionable **Retry** button that dispatches the reload event.
3. **Empty State:** Display an intentional empty-state widget when a query succeeds with zero items.
4. **Responsive Layout:** Build adaptive layouts using `lib/core/utils/responsive.dart` (`ResponsiveLayout` and standard breakpoints: `mobile < 600`, `tablet 600–1023`, `desktop >= 1024`).

---

## 4. Mandatory Commit-Synced Documentation Rule

Every logical development step MUST stay strictly synchronized between Git history and `README.md`:

- Commit each logical step individually using **Conventional Commits** format:
  `<type>(step-XX): <short description>`
  *(Allowed types: `feat`, `fix`, `chore`, `refactor`, `test`, `docs`, `ci`)*
- In the **same commit**, update `README.md` (written in clear Arabic with English technical terms) by adding the matching chronologically ordered section (`## الخطوة XX: ...`) explaining:
  - The step's goal and simulated team role/handoff.
  - Files created or modified.
  - Architectural reasoning.
  - Verification command(s).

---

## 5. Mandatory Pre-Commit Quality Gate

Before creating **any** Git commit, you MUST run and pass all three verification checks locally with zero errors:

```bash
dart format .
flutter analyze
flutter test
```

Never commit unformatted code, analyzer warnings/errors, or failing tests.

---

## 6. Progressive GitHub Actions CI/CD Rule

- **DO NOT rewrite GitHub Actions workflows from scratch.**
- This template includes a curated 4-level progressive CI/CD curriculum inside `docs/workflows/`:
  - `docs/workflows/level1_lint.yml` — Format & Static Analysis
  - `docs/workflows/level2_test.yml` — Quality & Automated Tests with Coverage
  - `docs/workflows/level3_apk_artifact.yml` — Test & Build Android APK Artifact
  - `docs/workflows/level4_full_cd.yml` — Full Release (APK) & Flutter Web CD to GitHub Pages
- Whenever a project advances to the next CI/CD stage, upgrade `.github/workflows/ci.yml` strictly by copying the matching template file from `docs/workflows/`.
