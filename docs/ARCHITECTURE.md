# Architecture

GeoReminder follows **Clean Architecture** with a feature-first folder layout and **Riverpod** for dependency injection and state.

## Layered overview

```
┌─────────────────────────────────────────────┐
│ Presentation  screens · widgets · providers  │  Flutter + Riverpod
├─────────────────────────────────────────────┤
│ Domain        entities · repository (abstract)│  Pure Dart, no Flutter/Firebase
├─────────────────────────────────────────────┤
│ Data          models · datasources · repos    │  Firestore · Hive · Dio
└─────────────────────────────────────────────┘
        ▲ services (cross-cutting): firebase, hive, geofence, notifications, location
```

Dependencies always point **inward**: presentation depends on domain, data implements domain. The domain layer has zero knowledge of Flutter, Firebase, or Hive — it only defines entities and abstract repository contracts.

## Feature structure

Every feature is self-contained:

```
features/<feature>/
  data/
    datasources/   # ReminderRemoteDataSource (Firestore), ReminderLocalDataSource (Hive)
    models/        # ReminderModel extends ReminderEntity, (de)serialization + Hive adapter
    repositories/  # ReminderRepositoryImpl implements ReminderRepository
  domain/
    entities/      # ReminderEntity, ReminderCategory — immutable, Equatable
    repositories/  # ReminderRepository (abstract)
  presentation/
    providers/     # Riverpod providers wiring datasources -> repo -> UI
    screens/       # full pages
    widgets/       # feature-local composable widgets
```

Features present: `auth`, `reminders`, `locations`, `dashboard`, `search`, `profile`, `settings`.

## State management (Riverpod)

- **Providers** are the composition root. `reminderRepositoryProvider` builds a `ReminderRepositoryImpl` from `reminderRemoteDataSourceProvider`, `reminderLocalDataSourceProvider`, and `networkInfoProvider`. Swapping an implementation for tests or a different backend is a one-line change.
- **StateNotifier** drives imperative flows (`AuthActionsNotifier`, `ReminderActionsNotifier`) and exposes `AsyncValue` so screens render loading/error/data uniformly.
- **StreamProvider** (`remindersStreamProvider`) exposes the live, offline-first reminder list. Derived providers (`activeRemindersProvider`, `completedRemindersProvider`, `filteredActiveRemindersProvider`) compute views without rebuilding the source — keeping rebuilds scoped.
- `autoDispose` is used on screen-scoped providers to release listeners when a route is popped.

## Offline-first data flow

```
UI ──watch──> remindersStreamProvider
                   │
                   ▼
        ReminderRepositoryImpl
           ├── emits Hive cache immediately (fast first paint, offline)
           └── if online: Firestore snapshot ──> writes into Hive ──> Hive emits again
```

Writes go to Hive first (instant UI), then to Firestore when connectivity is available. Firestore's own offline persistence is also active as a second safety net. This satisfies "offline reminder access" and "sync when online".

## Geofencing pipeline

```
Geolocator position stream (25 m filter)
        │
        ▼
GeofenceService._onPosition
        ├── load enabled & active reminders from Hive
        ├── Haversine distance to each
        ├── within radius? check cooldown (triggered box)
        └── fire local notification + record timestamp
```

Pure geometry (`DistanceCalculator.haversine`) lives in `core/utils` and is unit-tested independently of any plugin.

## Routing

`go_router` with a single `appRouterProvider`. A `GoRouterRefreshStream` bridges the auth stream to the router so redirects re-evaluate on sign-in/out. Unauthenticated users are redirected to `/login`; authenticated users land on `/home/dashboard`. The four primary tabs live under a `ShellRoute` with a persistent `NavigationBar`.

## Theming

`AppTheme` builds light and dark `ThemeData` from a shared token set (`AppColors`, `AppSpacing`, `AppTypography` with Google Fonts Inter). The active `ThemeMode` is persisted in Hive via `themeModeProvider`. All widgets read tokens through `BuildContext` extensions (`context.colors`, `context.text`) — no hard-coded colors in feature code.

## SOLID in practice

- **S** — Each datasource has one responsibility (remote vs local); the repository orchestrates.
- **O** — New reminder categories are added by extending the `ReminderCategory` enum; nothing else changes.
- **L** — `ReminderModel` is a drop-in `ReminderEntity`; the UI never knows which it holds.
- **I** — Repository interfaces are narrow and feature-specific.
- **D** — Presentation depends on abstractions (`ReminderRepository`), wired via providers, not on concretions.

## Testing strategy

- **Unit**: pure logic — `Validators`, `DistanceCalculator`, `ReminderCategory.fromId`.
- **Repository**: `ReminderRepositoryImpl` with mocktail mocks of datasources + network, asserting online/offline branching.
- **Widget**: `CategoryChip` rendering and tap behavior.

Run all with `flutter test`.
