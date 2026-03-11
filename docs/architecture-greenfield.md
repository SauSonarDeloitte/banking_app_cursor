# Enterprise Flutter Architecture — Greenfield (Multi-Module)

A common, domain-agnostic architecture for enterprise Flutter apps. Use when starting a new project or standardising across multiple products or modules. Applies to all domains (e.g. insurance, banking, retail, health).

---

## Folder Structure (Recommended)

The structure is defined by **architectural layers**, not by feature names. App and core hold bootstrap and cross-cutting concerns; shared holds reuse; features hold one folder per feature, each with the same three layers.

```
lib/
├── app/                        # Bootstrap: app entry, router, root DI/providers
├── core/                       # Shared infrastructure (no feature logic)
│   ├── network/                # HTTP client, base URL, interceptors
│   ├── errors/                 # Error types and handling
│   ├── logging/                # Logging configuration
│   ├── config/                 # Environment and app config
│   ├── platform/               # Native integration: method-channel wrappers, platform interfaces
│   └── helpers/                # App-wide helpers: formatting, validation, date/time, string, crypto
├── shared/                     # Reusable across all features
│   ├── widgets/                # Buttons, inputs, loaders, etc.
│   ├── theme/                  # Colors, typography, theme data
│   └── extensions/             # String, context, etc.
└── features/
    └── <feature>/               # One folder per feature; same 3 layers inside each
        ├── presentation/       # UI layer: screens, widgets, Bloc/Notifier, route registration
        ├── domain/             # Business layer: entities, repository interfaces, use cases (no Flutter)
        └── data/               # Data layer: repository impl, remote/local data sources, DTOs, mappers
```

- **app** — Where the app starts and where the router and global providers are wired. No feature-specific code.
- **core** — Network, errors, logging, config, platform integration, and app-wide helpers. Shared by all features; no business rules.
- **shared** — UI and utilities reused across features. No feature-specific behaviour.
- **features/&lt;feature&gt;** — One directory per feature or module; the name is a placeholder. Every feature repeats the same three layers: **presentation**, **domain**, **data**. The architecture is the layering, not the list of feature names.

---

## Packages (Recommended)

Suggested dependencies for a new project following this architecture:

| Purpose | Packages | Role |
|--------|----------|------|
| **State management** | flutter_riverpod, riverpod_annotation (or bloc, flutter_bloc) | Centralised state and business logic; use Riverpod or BLoC per team choice |
| **Navigation** | go_router | Declarative routing, deep links, redirects |
| **Networking** | dio | HTTP client; optional retrofit-style wrapper in core |
| **Dependency injection** | Riverpod (if using Riverpod) or get_it | Provide API client, repositories, and state from a single place |
| **Code quality** | flutter_lints | Recommended lint and analysis rules |
| **Immutability** | equatable | Value equality for state and domain models |
| **Testing** | mocktail, flutter_test, integration_test | Unit, widget, and integration tests |
| **Local storage** | shared_preferences (or flutter_secure_storage) | Simple key-value or secure storage |
| **Local database (offline-first)** | drift, sqflite, hive, or isar | When features need queryable local DB and sync; choose one and use consistently |
| **Optional** | intl (formatting), sentry_flutter (errors), firebase_core / firebase_messaging (push) | As needed for i18n, monitoring, and push |

Choose either **Riverpod** or **BLoC + get_it** for state and DI. Use a single local-database approach when offline-first is required.

---

## Overview
- **Platform:** Flutter
- **State management:** Riverpod (or BLoC if team prefers)
- **Navigation:** go_router
- **Networking:** Dio (optionally behind a thin client abstraction in core)
- **DI:** Riverpod providers (or get_it if using BLoC)
- **Code style:** flutter_lints plus project-specific rules

## Dependency Rules (Must Follow)
- **presentation → domain only.** No API or data source imports in UI layer.
- **domain** has no Flutter imports and no dependency on data layer; only pure Dart.
- **data** implements domain repository interfaces; DTOs mapped to domain entities.
- Cross-feature use only via shared/core abstractions or domain interfaces.
- All new features follow the same feature template (presentation/domain/data).

## State Management Rules
- Widgets are dumb: no business logic in UI.
- Async work in Notifiers (Riverpod) or BLoCs/Cubits; state immutable.
- Naming: `<Feature>State`, `<Feature>Notifier` or `<Feature>Bloc`.

## Data & Networking
- All API calls go through core network client + feature data sources/repositories.
- DTOs are mapped to domain models in data layer only.
- Error handling: single standard (e.g. Result/Either or sealed ApiResult) used everywhere.
- Timeouts, retry, logging: defined in core and applied consistently.

---

## Domain Layer Architecture

The domain layer defines **what** the feature does, not how data is fetched or how the UI looks. It is pure Dart (no Flutter imports) so it stays testable and reusable across modules or platforms.

- **Entities** — Core business objects. Immutable, with value equality. No API or DB types; only domain concepts.
- **Repository interfaces** — Contracts for reading and writing data (e.g. get user, save order). Defined in domain; implemented in data. Presentation and use cases depend only on these interfaces.
- **Use cases** — Single-responsibility operations that orchestrate one or more repository calls and apply business rules. One use case per user-facing action (e.g. submit claim, fetch dashboard). Use cases call repository interfaces only; they do not know about HTTP, method channels, or local DB.
- **Domain exceptions / errors** — Business-level failure types (e.g. validation failed, not found). Data layer maps platform or API errors into these; presentation handles them uniformly.

Domain code must not depend on presentation or data implementation details. This keeps the architecture consistent across all domains (insurance, banking, retail, etc.).

---

## Data Layer Architecture

The data layer implements **how** data is read and written: remote APIs, local database, and (via core) native platform. It implements domain repository interfaces and hides DTOs and platform details from the rest of the app.

### Repositories

- **One repository implementation per domain aggregate or feature area.** The interface lives in the feature’s domain layer; the implementation lives in the feature’s data layer.
- **Repository as single entry point** — Presentation and use cases call only the repository. The repository decides whether to call a remote data source, a local data source, or both (e.g. offline-first).
- **Return types** — Repositories return domain entities or a shared result type (success/error). They map DTOs to domain models inside the data layer; no DTOs leak into domain or presentation.
- **Testability** — Repository interfaces are easy to mock in unit tests for use cases and presentation.

### Data sources

- **Remote** — API calls via the core HTTP client. Feature-specific endpoints and DTOs live in the feature’s data layer; shared client and interceptors live in core.
- **Local** — When a feature needs a local database (e.g. offline-first), introduce a local data source (or DAO) in the same feature’s data layer. The repository uses it to read/write and, if needed, to sync with the remote source. Keep DB access inside the data layer only.

### Offline-first (when local database is involved)

- **Local-first reads** — Prefer reading from the local database so the UI works without network. Refresh from remote in the background when possible.
- **Writes** — Write to local storage first so the user gets immediate feedback; queue or sync to the server when connectivity is available. Define a clear sync strategy (e.g. last-write-wins, or conflict resolution rules) and document it per feature.
- **Sync and invalidation** — Decide when to sync (on focus, periodic, or manual) and when to invalidate or clear local data (e.g. on logout, or when server says data is stale). Keep sync logic in the data layer (repository or a dedicated sync component).
- **Consistency** — Use one local DB technology across the app (e.g. one of drift, sqflite, hive, isar) and one pattern for “remote + local” repositories so all modules behave predictably.

---

## Native Feature Handling (Method Channels)

When a feature needs native capabilities (e.g. biometrics, secure storage, device APIs, SDKs that exist only on platform code), use **platform channels** (method channels / FFI) in a consistent way so the app stays testable and domain-agnostic.

- **Core platform layer** — Provide a single place (e.g. under core/platform) where method channels are invoked. Expose **platform interfaces** (abstract contracts) that describe the operations (e.g. get device id, read secure value). Implement these with method-channel calls; in tests, provide fake implementations.
- **Feature use** — Features do not call method channels directly. They depend on the platform interface (or a use case that uses it). The implementation is injected from core. This keeps domain and presentation free of platform code and allows swapping or mocking native behaviour per environment.
- **Documentation** — Document each channel name, method names, and argument/return shapes so Android and iOS implementations stay in sync. Use the same contract for all domains that need that capability.

---

## Helpers

Helpers are small, stateless utilities used across features. Centralising them in **core/helpers** (or shared when they are UI-related) avoids duplication and keeps behaviour consistent.

- **Where they live** — **Core/helpers:** formatting (dates, numbers, currency), validation (email, phone, length), string manipulation, crypto or encoding, and other non-UI utilities. **Shared:** UI-related helpers (e.g. layout, responsive breakpoints) if they depend on Flutter.
- **What they are** — Pure functions or small classes with no side effects where possible. Easy to unit test. No feature-specific business rules; only generic, reusable operations.
- **Usage** — Domain and data layers may use core helpers (e.g. for validation or formatting before mapping to entities). Presentation may use core or shared helpers for display. Do not put feature logic inside helpers; keep them domain-agnostic so they can be reused across modules.

---

## CI/CD

Define a single, repeatable pipeline for all modules so builds, quality checks, and releases are consistent across the enterprise.

- **Build** — Single command (or script) to build debug/release for all target platforms (e.g. Android, iOS, web). Use flavour or scheme for environments (dev, staging, prod). Version and build number should come from one source (e.g. CI or version file).
- **Quality gates** — Run on every commit or PR: **static analysis** (lint, analyse), **unit tests**, **widget tests**, and (if applicable) **integration tests**. Fail the pipeline if any of these fail. Optionally enforce coverage thresholds.
- **Artifacts** — Produce build artifacts (APK, AAB, IPA, web build) in a consistent path or artifact store. Sign release builds in CI with secrets; do not commit signing keys.
- **Deploy** — Automate deployment to stores (e.g. Play Store, App Store) or to internal distribution (e.g. Firebase App Distribution, TestFlight). Use the same pipeline pattern for all products/modules; only config (bundle id, app name, keys) should differ.
- **Environments** — Support at least dev and production (and optionally staging). Config (API base URL, feature flags, analytics keys) should be injectable per build flavour or environment so the same codebase can be used across domains and products.

---

## How to Add a New Feature (Greenfield)
1. Create `features/<feature>/domain`: entities, repository interface, use cases.
2. Implement repository and data sources in `features/<feature>/data`.
3. Add presentation: screens, widgets, state (Notifier/Bloc), and register route.
4. Wire DI (providers or get_it) and add route in app router.
5. Add tests: unit for use cases and repository; widget tests for key screens; integration for critical flows.

## Testing Standards
- **Unit:** domain (use cases, entities) and data (mappers, repository with mocked client).
- **Widget:** key screens and states.
- **Integration:** critical user flows (login, main journey).

## Summary Table

| Aspect           | Here App (Current)     | Greenfield (Recommended)        |
|-----------------|------------------------|----------------------------------|
| State           | BLoC + Cubit, get_it  | Riverpod or BLoC + get_it       |
| Structure       | feature/ + flat modules| features/ with presentation/domain/data |
| Domain layer    | Mixed with data        | Explicit, no Flutter             |
| Routing         | go_router in utils/   | go_router in app/                |
| Result type     | ApiResult<T>           | ApiResult or Result/Either       |
| New feature     | Route + feature + locator | Domain → Data → Presentation + route |
