# Assignment App — Offline Cache & State Management

A Flutter application with full CRUD, **offline-first** architecture, **Provider** state management, **Hive** local storage, and **Repository Pattern**.

---

## Branch

```
feature/offline-cache-and-state-manangement
```

---

## Tools & Packages

| Package | Version | Purpose |
|---------|---------|---------|
| `provider` | ^6.1.2 | State management (ChangeNotifier) |
| `hive` | ^2.2.3 | Local NoSQL database for offline cache |
| `hive_flutter` | ^1.1.0 | Flutter integration for Hive |
| `http` | ^1.2.2 | REST API calls to JSONPlaceholder |
| `connectivity_plus` | ^6.0.3 | Detect online/offline status |

**API:** JSONPlaceholder — `https://jsonplaceholder.typicode.com/posts`  
**Docs:** https://jsonplaceholder.typicode.com/guide

---

## Architecture

```
UI (screens)
    │
    ▼
CourseProvider  (Provider / ChangeNotifier)
    │  — manages: loading, success, error, empty states
    │  — handles: optimistic UI + rollback
    │
    ▼
CourseRepository
    │  — decides: API vs cache based on connectivity
    │  — syncs cache after every successful API call
    │
    ├──► CourseRemoteDataSource  (HTTP only — no state, no storage)
    │
    └──► CourseLocalDataSource   (Hive only — no HTTP, no state)
```

Each layer has exactly one responsibility. Nothing leaks across layers.

---

## Offline & State Management Approach

### Offline-First (Hive)
1. App opens → `CourseRepository.getCourses()` checks connectivity
2. **Online:** Fetches from API → saves result to Hive cache → returns data
3. **Offline:** Skips API → loads from Hive cache → shows orange offline banner
4. **No cache + offline:** Shows clear error with retry button
5. All write operations (add/update/delete) require connectivity and update the local cache on success

### State Management (Provider)
`CourseProvider` exposes four named states:
- `idle` — initial, nothing started
- `loading` — API/cache call in progress (shows LinearProgressIndicator)
- `success` — data ready, list rendered
- `error` — shows error UI with retry
- `empty` — zero results, shows empty-state illustration

### Optimistic UI
- **Delete:** Item removed from list immediately; re-inserted on API failure
- **Add:** Placeholder inserted immediately; replaced with real data on success; removed on failure
- **Update:** Row updated immediately; reverted to original on failure

### Additional UX
- **Pull-to-refresh** — drag down on list to force API sync
- **Search/Filter** — tap 🔍 in AppBar; filters by title or description in real time
- **Offline banner** — orange strip shown when serving cached data

---

## Screenshots

> Run the app and add screenshots here.

| Dashboard | Courses List | Offline Mode | Search |
|-----------|-------------|--------------|--------|
| *(screenshot)* | *(screenshot)* | *(screenshot)* | *(screenshot)* |

---

## Setup

```bash
flutter pub get
flutter run
```

Requires: Flutter 3.x · Dart 3.x · Internet for first load

---

## File Structure

```
lib/
├── main.dart                          # Hive init + MultiProvider setup
├── models/
│   ├── course_model.dart              # Hive-annotated model
│   └── course_model.g.dart            # Generated Hive adapter
├── data/
│   ├── local/
│   │   └── course_local_datasource.dart   # Hive read/write
│   ├── remote/
│   │   └── course_remote_datasource.dart  # HTTP only
│   └── repository/
│       └── course_repository.dart         # Offline-first logic
├── providers/
│   └── course_provider.dart           # State + optimistic UI
├── screens/
│   ├── courses_screen.dart            # List, search, pull-to-refresh
│   ├── course_form_screen.dart        # Add / Edit form
│   ├── dashboard_screen.dart
│   ├── detail_screen.dart
│   ├── login_screen.dart
│   └── registration_screen.dart
├── controllers/
│   └── auth_controller.dart           # Auth (unchanged)
├── validators/
│   └── app_validator.dart
└── enums/
    └── app_enums.dart
```
