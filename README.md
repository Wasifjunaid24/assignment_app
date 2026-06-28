# Assignment App — Course API Integration

A Flutter multi-screen application featuring authentication and full **CRUD** operations against the **JSONPlaceholder** REST API.

---

## Branch

```
feature/course-api-integration
```

All new API work lives in this branch.

---

## API Used

**JSONPlaceholder** — `https://jsonplaceholder.typicode.com`

Endpoint: `/posts` (used as "courses")

Documentation followed: https://jsonplaceholder.typicode.com/guide

JSONPlaceholder is a free fake REST API for testing and prototyping.  
It supports GET, POST, PUT, PATCH, and DELETE — though mutations are simulated (data is not persisted server-side).

---

## Features

### Authentication (existing)
- Registration with full validation (name, email, password strength, gender)
- Login / Logout
- Dashboard with local subject cards

### Course API — CRUD (new)
| Operation | HTTP Method | Endpoint | Description |
|-----------|-------------|----------|-------------|
| Fetch courses | GET | `/posts?_limit=10` | Load 10 posts as courses |
| Add course | POST | `/posts` | Create a new course |
| Update course | PUT | `/posts/{id}` | Edit title & description |
| Delete course | DELETE | `/posts/{id}` | Remove a course |

---

## Architecture

```
lib/
├── controllers/
│   ├── auth_controller.dart      # Auth state (existing)
│   └── course_controller.dart    # CRUD state: loading / success / error
├── models/
│   ├── user_model.dart           # User entity (existing)
│   └── course_model.dart         # Course entity + fromJson / toJson
├── services/
│   └── course_service.dart       # All HTTP calls (service layer)
├── screens/
│   ├── registration_screen.dart  # (existing)
│   ├── login_screen.dart         # (existing)
│   ├── dashboard_screen.dart     # Updated: Course API banner added
│   ├── detail_screen.dart        # (existing)
│   ├── courses_screen.dart       # NEW: list + delete + navigate to form
│   └── course_form_screen.dart   # NEW: add / edit form
├── validators/
│   └── app_validator.dart        # (existing)
├── enums/
│   └── app_enums.dart            # (existing)
└── main.dart                     # Routes including /courses
```

**Separation of concerns:**
- `CourseService` — pure HTTP; no Flutter widgets, no state
- `CourseController` — state management (`ChangeNotifier`); no HTTP
- Screens — UI only; call controller methods

---

## State Handling

Every API call goes through three states managed by `CourseController`:

- `CourseState.loading` — shows `CircularProgressIndicator` or `LinearProgressIndicator`
- `CourseState.success` — renders the data list or a SnackBar confirmation
- `CourseState.error` — shows error message with a Retry button

---

## Screenshots

> Add screenshots here after running the app on a device or emulator.

| Dashboard | Courses List | Add Course | Edit Course |
|-----------|-------------|------------|-------------|
| *(screenshot)* | *(screenshot)* | *(screenshot)* | *(screenshot)* |

---

## Setup & Run

```bash
# Install dependencies
flutter pub get

# Run on connected device / emulator
flutter run
```

**Requirements:** Flutter 3.x, Dart 3.x, internet connection (for API calls).

---

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| `http` | ^1.2.2 | HTTP requests to JSONPlaceholder |
| `cupertino_icons` | ^1.0.8 | iOS-style icons |

---

## Submission

- **Repository branch:** `feature/course-api-integration`
- **ZIP:** `assignment_app_crud.zip` (full project)
