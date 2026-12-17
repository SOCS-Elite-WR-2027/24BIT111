# Workiva — Implementation Plan

## 1. Goal
**Application Name:** Workiva  
**Working Folder:** `Source-Code/`  

Residents often struggle to coordinate or find reliable information about workshop organizers in their neighbourhood. **Workiva** provides an offline-first, shared mobile workspace to record neighbourhood workshop details, maintain organizer records, update workshop and follow-up statuses over time, connect residents with organizers, and retrieve a clear summary of current community status.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Items (Material 3 `NavigationBar`)
1. **Overview** — Status summary dashboard, upcoming workshops, and urgent follow-ups.
2. **Workshops** — Searchable and filterable directory of neighbourhood workshops.
3. **Organizers** — Directory of neighbourhood workshop organizers and their specialties.
4. **Follow-ups** — Community needs and follow-up action items linked to workshops.

### Screens (One Line Each)
- `HomeShell`: Hosts the 4-tab Material 3 `NavigationBar`, app bar title, and light/dark theme toggle.
- `OverviewScreen`: Displays status summary cards (planned, active, completed, needs follow-up), upcoming workshops, and pending follow-ups.
- `WorkshopsScreen`: Lists all workshop records with keyword search, status filter chips, and quick navigation to details or creation.
- `WorkshopDetailScreen`: Shows full workshop details, organizer link, status progression controls, and linked follow-up items.
- `WorkshopFormScreen`: Creates or edits a workshop record with validation for title, category, schedule, location, organizer, and status.
- `OrganizersScreen`: Lists neighbourhood workshop organizers with search and a form dialog to add or update organizer records.
- `OrganizerDetailScreen`: Displays an organizer's contact details, neighbourhood area, bio, and all workshops they coordinate.
- `FollowUpsScreen`: Tracks community needs and follow-up tasks with resolved/pending filters, completion toggles, and quick creation.

---

## 3. Data Model & Offline-First Persistence

### Models
- **`Workshop`**
  - `id` (`String`), `title` (`String`), `category` (`String`), `description` (`String`), `location` (`String`), `scheduledAt` (`DateTime`), `status` (`WorkshopStatus`: `planned`, `active`, `completed`, `needsFollowUp`), `organizerId` (`String`), `participantCount` (`int`), `notes` (`String`), `updatedAt` (`DateTime`)
- **`Organizer`**
  - `id` (`String`), `name` (`String`), `phone` (`String`), `email` (`String`), `neighbourhoodArea` (`String`), `specialty` (`String`), `bio` (`String`)
- **`FollowUpItem`**
  - `id` (`String`), `workshopId` (`String`), `title` (`String`), `assigneeName` (`String`), `dueDate` (`DateTime`), `isResolved` (`bool`), `note` (`String`), `createdAt` (`DateTime`)

### Local Persistence Approach (Offline-First)
- Uses `shared_preferences` to persist serialized JSON collections (`workshops`, `organizers`, `followUps`, `themeMode`) locally on both Android and Chrome/Web with zero native database setup issues.
- `LocalStorageService` handles read/write operations and seeds realistic initial neighbourhood records on first launch.
- `WorkivaStore` (`ChangeNotifier`) acts as the reactive single source of truth in memory and flushes every mutation immediately to local storage.

---

## 4. Theme & `lib/` Folder Structure

### Theme
- Material 3 (`useMaterial3: true`) with `ColorScheme.fromSeed(seedColor: Color(0xFF0F766E))` for both `Brightness.light` and `Brightness.dark`.
- Consistent status badge colors mapped to `WorkshopStatus` values.
- User-selectable theme mode (System / Light / Dark) persisted locally.

### `Source-Code/lib/` Structure
```text
lib/
├── main.dart
├── theme/
│   └── app_theme.dart
├── models/
│   ├── workshop.dart
│   ├── organizer.dart
│   └── follow_up_item.dart
├── data/
│   └── seed_data.dart
├── services/
│   └── local_storage_service.dart
├── state/
│   └── workiva_store.dart
├── screens/
│   ├── home_shell.dart
│   ├── overview_screen.dart
│   ├── workshops_screen.dart
│   ├── workshop_detail_screen.dart
│   ├── workshop_form_screen.dart
│   ├── organizers_screen.dart
│   ├── organizer_detail_screen.dart
│   └── follow_ups_screen.dart
└── widgets/
    ├── status_badge.dart
    └── empty_state.dart
```

---

## 5. Milestones, Screenshots & Verification

| Milestone | Scope & Deliverables | Screenshot | Verification |
| :--- | :--- | :--- | :--- |
| **M1** | Material 3 light/dark theme, `HomeShell` with 4-tab `NavigationBar`, and initial `OverviewScreen` with seeded summary layout | `assets/screenshots/01-overview-dashboard.png` | `flutter analyze` (0 errors), `flutter test` |
| **M2** | Data models (`Workshop`, `Organizer`, `FollowUpItem`), `LocalStorageService`, `WorkivaStore`, and unit tests for CRUD & persistence | `assets/screenshots/02-offline-store-overview.png` | `flutter analyze` (0 errors), `flutter test` |
| **M3** | `WorkshopsScreen` (search + status filters) and `WorkshopDetailScreen` (full record + status update controls) | `assets/screenshots/03-workshops-directory.png` | `flutter analyze` (0 errors), `flutter test` |
| **M4** | `WorkshopFormScreen` (create & edit workshop records, persist updates over time) + form validation tests | `assets/screenshots/04-workshop-form.png` | `flutter analyze` (0 errors), `flutter test` |
| **M5** | `OrganizersScreen` and `OrganizerDetailScreen` (organizer directory, add/edit organizer, linked workshops) | `assets/screenshots/05-organizers-directory.png` | `flutter analyze` (0 errors), `flutter test` |
| **M6** | `FollowUpsScreen` (community needs, follow-up creation, completion toggles) + end-to-end widget tests | `assets/screenshots/06-follow-ups-tracker.png` | `flutter analyze` (0 errors), `flutter test` |

---

## 6. Risks & Open Questions
1. **Flutter & ADB Missing from `PATH`:** Step 1 audit confirmed `flutter` and `adb` are not currently recognized on `PATH`. Flutter SDK (and Android SDK / `adb` for Android builds) must be installed or added to `PATH` before Step 3 (`flutter create`) and Step 4/5 builds can execute.
2. **Git Repository Nesting:** `Test-application/` is already a Git repository (`origin` -> `https://github.com/SOCS-Elite-WR-2027/Common-Template.git` on `main`), while its parent folder (`Mobile app/`) also contains an empty `.git` (`master`, no remote). All Workiva commits and pushes should target `Test-application/` unless instructed otherwise.
3. **Commit Count Target:** Following 2 commits per checkpoint (change + `docs(changelog)`), Steps 1–5 cover 10 checkpoints (20 commits). If any milestone naturally splits into two commits, the count may be slightly higher without padding.
