---
description: "MVP task list — Tea Bag Collection Manager (Android, Sprints 1–3)"
---

# Tasks: Tea Bag Collection Manager — MVP

**Input**: Design documents from `specs/001-tea-collection-app/`

**Prerequisites**: plan.md ✅ spec.md ✅ research.md ✅ data-model.md ✅ contracts/ ✅

**Scope**: MVP only (Sprints 1–3, Android). US4 (LLM Search) deferred to v1.1.
See plan.md for v1 / v1.1 / v2 phases.

**Tests**: Security Rules tests (T013) are mandatory per the constitution.
Flutter service unit tests are included for the domain-critical services.
Widget tests for `CollectionScreen` and `AddEditScreen` are mandatory per constitution Principle II (see T064, T065 in Phase 7).

**Organization**: Tasks are grouped by user story to enable independent implementation
and testing of each story.

## Format: `[ID] [P?] [Story?] Description`

- **[P]**: Can run in parallel (different files, no shared dependencies)
- **[Story]**: Which user story this task belongs to (US1–US5 from spec.md)
- All file paths are project-relative

---

## Phase 1: Setup

**Purpose**: Flutter project, Firebase wiring, CI, Emulator — precondition for all phases.

- [x] T001 Create Flutter project: `flutter create --org com.teamaniac tea_maniac .` (overwrites template if already scaffolded)
- [x] T002 [P] Configure `.gitignore` — add Flutter, Firebase, and Dart tool entries; commit `firebase_options.dart` explicitly
- [x] T003 Create Firebase project in Firebase Console: enable Firestore (Native mode), Firebase Storage, Firebase Auth (Email/Password + Google Sign-In)
- [x] T004 Run `flutterfire configure` → generates `lib/core/firebase_options.dart`
- [x] T005 Add all MVP dependencies to `pubspec.yaml`: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`, `go_router`, `flutter_riverpod`, `image_picker`, `flutter_image_compress`, `cached_network_image`, `flutter_localizations`, `intl`; run `flutter pub get`
- [x] T005a [P] Add remaining MVP dependencies to `pubspec.yaml`: `shared_preferences`, `photo_view`, `share_plus`; run `flutter pub get`
- [x] T006 [P] Create Material 3 theme in `lib/core/theme/app_theme.dart` — warm tea palette (amber/brown primaries, seeded ColorScheme); export `AppTheme.light()` and `AppTheme.dark()`
- [x] T007 [P] Create ARB files `lib/core/l10n/app_ru.arb` and `lib/core/l10n/app_en.arb` with placeholder key structure (appTitle, common actions); add `flutter gen-l10n` config to `pubspec.yaml`; run `flutter gen-l10n`
- [x] T008 Create GoRouter config in `lib/core/router/router.dart` — define named routes for all screens with placeholder screens; export `appRouter`
- [x] T009 Create `lib/app.dart` — `MaterialApp.router` with `appRouter`, `AppTheme`, `AppLocalizations`, Riverpod `ProviderScope` in `lib/main.dart`
- [x] T010 Configure Firebase Emulator Suite: add `firebase.json` (firestore + storage + auth emulators); add `useEmulator: true` flag in `lib/core/constants/app_config.dart` (gated by Dart define)
- [x] T011 [P] Create GitHub Actions workflow `.github/workflows/flutter-ci.yml`: trigger on PR; steps: `flutter pub get`, `flutter analyze` (fail on warnings), `flutter test`
- [x] T012 Write Firestore Security Rules in `firestore.rules` per `contracts/firestore-security.md` — MVP: `/admins` collection existence check, anonymous field masking for `tea_bags`, trade proposal read/write rules, settings read rule
- [x] T013 Write Firestore Security Rules tests in `firestore-rules-tests/rules.test.js` — cover all 17 scenarios from `contracts/firestore-security.md`; configure `package.json` with `@firebase/rules-unit-testing` + Jest; verify all pass against Emulator
- [x] T014 [P] Create seed script `scripts/seed.dart` — reads filenames from `photos/`, parses `Brand_TeaName.ext` pattern, creates Firestore draft documents and uploads to Storage via Admin SDK or Emulator

**Checkpoint**: `flutter run -d android` opens a placeholder app; CI is green on an empty project; `firebase emulators:start` runs without errors; Security Rules tests pass.

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core models and services that ALL user stories depend on. No US work can
begin until this phase is complete.

**⚠ CRITICAL**: Complete before any Phase 3+ work.

- [x] T015 Create `TeaBag` model in `lib/models/tea_bag.dart` — all fields per `data-model.md` (name, brand, teaType enum, variety, country, imageUrl, quantity, acquisition, ratings, tags, notes, searchTokens, createdAt, updatedAt, createdBy); implement `fromJson(Map)` and `toJson()` manually (no code-gen); include `copyWith`
- [x] T016 [P] Create `TradeProposal` model in `lib/models/trade_proposal.dart` — fields: fromUserId, fromUserName, targetTeaBagId, targetTeaBagName, message, status ("pending"), createdAt; `fromJson`/`toJson`
- [x] T017 Create `AuthService` in `lib/services/auth_service.dart` — `signInWithEmail(email, password)`, `signInWithGoogle()`, `signOut()`, `Stream<User?> authStateChanges`, `Future<bool> isAdmin(String uid)` (Firestore `/admins/{uid}` existence check); expose `currentUser` getter
- [x] T018 [P] Wire `lib/main.dart`: `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`, enable Firestore offline persistence (`FirebaseFirestore.instance.settings = Settings(persistenceEnabled: true)`), `ProviderScope`, `runApp(const App())`
- [x] T019 [P] Create `ConnectivityService` in `lib/services/connectivity_service.dart` — wraps `Connectivity().onConnectivityChanged`; exposes `Stream<bool> isOnline` and `bool get isOnlineNow`

**Checkpoint**: Foundation ready — all user story phases can now begin.

---

## Phase 3: User Story 1 — Browse Collection (Priority: P1) 🎯 MVP Core

**Goal**: Admin and viewer can browse the full collection in grid mode, sort, filter by
type and rating, perform offline text search, and open detail cards.

**Independent Test**: Launch the app with seed data loaded. Verify: grid shows 47 cards;
sort by rating works; filter to "Green" type returns only green teas; text search "Dilmah"
returns matching cards; detail screen opens with full metadata; all works offline after
one sync.

### Implementation for User Story 1

- [x] T020 [US1] Create `TeaBagService.getCollection()` in `lib/services/tea_bag_service.dart` — `Stream<List<TeaBag>>` from `FirebaseFirestore.instance.collection('tea_bags').orderBy('createdAt', descending: true).snapshots()` mapped to `List<TeaBag>`
- [x] T021 [P] [US1] Add `TeaBagService.searchByTokens(String query)` — splits query to lowercase tokens, issues `where('searchTokens', arrayContains: token)` for single token; intersects results client-side for multi-token queries; returns `Future<List<TeaBag>>`
- [x] T022 [P] [US1] Add `TeaBagService._buildSearchTokens(TeaBag bag)` utility in `lib/services/tea_bag_service.dart` — tokenizes brand + name + variety + country + tags into lowercase single-word tokens
- [x] T023 [US1] Create Riverpod providers in `lib/features/collection/collection_providers.dart`: `collectionStreamProvider` (StreamProvider wrapping `TeaBagService.getCollection()`), `sortOrderProvider` (StateProvider<String>), `filterProvider` (StateNotifierProvider<FilterState>), `filteredCollectionProvider` (computed Provider applying sort + filter to stream data)
- [x] T023a [US1] Create `PreferencesService` in `lib/services/preferences_service.dart` — wraps `shared_preferences`; exposes `saveSortOrder(String)`, `loadSortOrder()`, `saveDisplayMode(String)`, `loadDisplayMode()`; called by `sortOrderProvider` on init and change to persist user preference across sessions
- [x] T024 [P] [US1] Create `RatingStars` widget in `lib/shared/widgets/rating_stars.dart` — accepts `value` (double? 1–5), `interactive` (bool), `onChanged` callback; renders filled/half/empty star icons; respects null as "not rated"
- [x] T025 [P] [US1] Create `TagChip` widget in `lib/shared/widgets/tag_chip.dart` — compact chip for displaying a single lowercase tag; optional `onDeleted` callback for edit mode
- [x] T026 [P] [US1] Create `EmptyState` widget in `lib/shared/widgets/empty_state.dart` — accepts `icon`, `title`, `subtitle`; used for empty collection and no search results
- [x] T027 [P] [US1] Create `TeaBagCard` widget in `lib/shared/widgets/tea_bag_card.dart` — fixed-height card with `cached_network_image` (imageUrl, placeholder shimmer color), brand text, name text, `RatingStars` (packaging, read-only, compact); taps navigate to DetailScreen
- [x] T028 [US1] Create `CollectionScreen` in `lib/features/collection/collection_screen.dart` — `Scaffold` with `AppBar` (collection count, sort icon button → bottom sheet, search icon → SearchScreen), `GridView.builder` (2-column fixed-height, driven by `filteredCollectionProvider`), FAB (add; admin only), filter FAB; shows `EmptyState` when list is empty
- [x] T029 [P] [US1] Create `FilterSheet` in `lib/features/collection/filter_sheet.dart` — `showModalBottomSheet` content: tea type chips (multi-select from local enum list), minimum rating selector (1–5 stars); "Apply" and "Reset" buttons; updates `filterProvider`
- [x] T030 [US1] Create `DetailScreen` in `lib/features/detail/detail_screen.dart` — full metadata display (photo hero, brand, name, type, variety, country, quantity, acquisition, ratings, tags, notes); fullscreen photo on tap (`photo_view` package); admin-only Edit and Delete icon buttons in AppBar; viewer-only "Request Trade" button in bottom bar; anonymous sees read-only data
- [x] T031 [US1] Create `SearchScreen` in `lib/features/search/search_screen.dart` — `SearchBar` or `TextField` with 300ms debounce (`Timer`); calls `TeaBagService.searchByTokens()`; shows result list (`TeaBagCard` compact list style) or `EmptyState`; works offline
- [x] T032 [P] [US1] Add GoRouter routes for `CollectionScreen` (root `/`), `DetailScreen` (`/detail/:id`), `SearchScreen` (`/search`), and fullscreen photo viewer (`/photo`) in `lib/core/router/router.dart`
- [x] T033 [US1] Add ARB strings for collection screen: `collectionTitle`, `itemCount`, `sortBy`, `filterBy`, `noItems`, `noResults`, `searchHint`; re-run `flutter gen-l10n`

**Checkpoint**: Admin can browse seed data in the grid, sort by newest/name/rating, filter
by type, text-search by brand/name, and open detail cards — all offline after first load.

---

## Phase 4: User Story 2 — Add Tea Bag — Quick Capture (Priority: P2)

**Goal**: Admin photographs a new tea bag, fills mandatory fields (name + brand), optionally
fills details, and saves. Entry appears in the grid. Photo upload requires connectivity.

**Independent Test**: From CollectionScreen FAB, navigate to AddEditScreen, take or select
a photo, enter name "Test Tea" and brand "Test Brand", tap Save. Verify: new card appears
in the grid; photo loads; entry is searchable by name.

### Implementation for User Story 2

- [x] T034 Create `StorageService` in `lib/services/storage_service.dart` — `Future<String?> uploadPhoto(File localFile, String teaBagId)`: check `ConnectivityService.isOnlineNow` (return null + show snackbar if offline); `flutter_image_compress` to JPEG ≤ 500 KB (dynamic quality 85→40); upload to `tea_bags/{teaBagId}/main.jpg` in Firebase Storage; return public download URL
- [x] T035 [US2] Add `TeaBagService.add(TeaBag tea, File? photo)` in `lib/services/tea_bag_service.dart` — generate Firestore auto-id, call `StorageService.uploadPhoto()` if photo provided, set `imageUrl`, call `_buildSearchTokens`, write document; return saved `TeaBag` with populated `id`
- [x] T036 [P] [US2] Create `ImagePickerWidget` in `lib/features/add_edit/image_picker_widget.dart` — camera button + gallery button; shows captured/selected image preview; exposes `onImageSelected(File)` callback; shows offline warning overlay when `ConnectivityService.isOnlineNow == false`
- [x] T037 [US2] Create `AddEditScreen` in `lib/features/add_edit/add_edit_screen.dart` — accepts optional `TeaBag? initial` parameter (null = add mode, non-null = edit mode); single-scroll form with sections: Photo (`ImagePickerWidget`), Required fields (name, brand text fields), Tea type chips (from local enum), Optional fields (variety, country, quantity spinner, acquisition source + date, packaging rating, taste rating + "not tasted" checkbox, tags input + chips, notes text area); Save button at bottom (disabled if name or brand empty); calls `TeaBagService.add()` on save; navigates back on success with success snackbar
- [x] T038 [US2] Add GoRouter route for `AddEditScreen` (`/add`, `/edit/:id`); connect CollectionScreen FAB (admin only) to `/add` route
- [x] T039 [P] [US2] Add ARB strings for add/edit screen: `addTitle`, `editTitle`, `fieldName`, `fieldBrand`, `fieldTeaType`, `fieldCountry`, `fieldQuantity`, `fieldNotes`, `saveButton`, `photoRequired`, `offlinePhotoWarning`, `aiAutofillButton` (placeholder for v1); re-run `flutter gen-l10n`

**Checkpoint**: Admin can add a new tea bag end-to-end in ≤ 4 taps; photo appears in
grid card; offline photo warning shown when no connectivity.

---

## Phase 5: User Story 3 — Edit, Delete & Quick Reference (Priority: P3)

**Goal**: Admin can edit any field of an existing tea bag (including photo replacement)
and delete entries with confirmation. Tags can be added inline during add/edit.

**Independent Test**: Open an existing entry, change the brand name, save, verify change
persists in grid and detail. Open same entry, delete with confirmation, verify it disappears.
Add a new tag in the edit form, save, verify tag appears on detail screen.

### Implementation for User Story 3

- [x] T040 [US3] Add `TeaBagService.update(TeaBag tea, File? newPhoto)` in `lib/services/tea_bag_service.dart` — if `newPhoto` provided, upload new photo, update `imageUrl`, delete old file from Storage (`tea_bags/{id}/main.jpg` replaced by overwrite); regenerate `searchTokens`; write updated Firestore document with `updatedAt: Timestamp.now()`
- [x] T041 [P] [US3] Add `TeaBagService.delete(String teaBagId)` — delete Firestore document at `/tea_bags/{teaBagId}`; delete `tea_bags/{teaBagId}/main.jpg` from Firebase Storage (ignore Storage 404 errors)
- [x] T042 [US3] Wire `AddEditScreen` in edit mode: when navigating to `/edit/:id`, load existing `TeaBag` from `TeaBagService`, pre-populate all form fields; Save button calls `TeaBagService.update()`; show success snackbar on return
- [x] T043 [US3] Add delete confirmation dialog in `DetailScreen` — `showDialog` with destructive "Delete" button and "Cancel"; on confirm call `TeaBagService.delete()` and navigate back to `CollectionScreen`
- [x] T044 [P] [US3] Add inline tag input in `AddEditScreen` — text field + "Add" icon that appends to tags list; each tag shown as `TagChip` with delete (×) button; tags stored as lowercase strings
- [x] T045 [P] [US3] Add ARB strings for edit/delete: `deleteConfirmTitle`, `deleteConfirmBody`, `deleteButton`, `cancelButton`, `updateSuccess`, `deleteSuccess`; re-run `flutter gen-l10n`

**Checkpoint**: Admin can edit any field and see changes immediately in the grid; deletion
with confirmation removes the entry; tags can be managed inline during add/edit.

---

## Phase 6: User Story 5 — Viewer Role & Trade Proposals (Priority: P5)

**Goal**: Registered viewers browse read-only catalog; submit trade proposals for specific
items; admin can export collection; public catalogue toggle works.

**Independent Test**: Sign in as a viewer (non-admin UID). Verify: no FAB, no Edit/Delete
buttons in AppBar. Open a detail card — see "Request Trade" button. Tap it, fill a message,
submit. Verify trade proposal document created in Firestore. Sign in as admin, navigate to
Settings, toggle public catalogue on. Sign out — verify anonymous browse works (no ratings
visible).

### Implementation for User Story 5

- [x] T046 [US5] Create `SignInScreen` in `lib/features/auth/sign_in_screen.dart` — email/password fields + Google Sign-In button; calls `AuthService.signInWithEmail()` / `signInWithGoogle()`; shows error snackbar on failure; navigates to `CollectionScreen` on success
- [x] T047 [US5] Wire GoRouter redirect in `lib/core/router/router.dart` — `redirect` callback: if `AuthService.currentUser == null` and route is not `/signin` or `/collection` (anonymous), redirect to `/signin`; if signed in and on `/signin`, redirect to `/`
- [x] T048 [P] [US5] Create `currentUserProvider` (StreamProvider wrapping `AuthService.authStateChanges`) and `isAdminProvider` (FutureProvider derived from currentUser UID + `AuthService.isAdmin()`) in `lib/features/auth/auth_providers.dart`
- [x] T049 [US5] Apply role-based UI across all screens using `isAdminProvider`: hide Add FAB in `CollectionScreen`; hide Edit/Delete in `DetailScreen`; show "Request Trade" button in `DetailScreen` for authenticated non-admin users; hide trade button for anonymous
- [x] T050 [P] [US5] Create `TradeProposalService` in `lib/services/trade_proposal_service.dart` — `Future<void> submit(TradeProposal proposal)` writes to `/trade_proposals/{auto-id}` in Firestore
- [x] T051 [US5] Create `TradeProposalScreen` in `lib/features/trade/trade_proposal_screen.dart` — shows target tea bag name/photo; optional message `TextField` (max 500 chars); Submit button calls `TradeProposalService.submit()`; success → navigate back with snackbar
- [x] T052 [US5] Create `SettingsScreen` in `lib/features/settings/settings_screen.dart` — sections: Language (ru/en locale switcher, updates app locale via `localeProvider`), Theme (light/dark/system), Admin-only: Public Catalogue toggle (reads/writes `/settings/global.publicCatalogueEnabled` in Firestore), Export (CSV / JSON download of all tea bags via `TeaBagService.getCollection()`)
- [x] T052a [P] [US5] Create `ProposalsListScreen` in `lib/features/trade/proposals_list_screen.dart` — admin-only read-only list of all `/trade_proposals` from Firestore; shows sender name, target tea bag name, message, date, and status badge ("pending"); no status-change controls in MVP (full proposal management is v1); navigated from `SettingsScreen` or `CollectionScreen` AppBar icon (admin only)
- [x] T053 [P] [US5] Implement `localeProvider` (StateProvider<Locale>) in `lib/core/l10n/locale_provider.dart`; wire to `MaterialApp.locale` in `app.dart`; persist selection to SharedPreferences or a simple top-level Hive box
- [x] T054 [P] [US5] Implement CSV/JSON export in `SettingsScreen`: fetch all tea bags, serialize to CSV (brand, name, type, country, tags, quantity, ratings) or JSON array; trigger OS share sheet via `share_plus` package
- [x] T055 [US5] Add GoRouter routes for `SignInScreen` (`/signin`), `TradeProposalScreen` (`/trade/:teaBagId`), `SettingsScreen` (`/settings`); add Settings icon button in `CollectionScreen` AppBar
- [x] T056 [P] [US5] Add ARB strings for auth/trade/settings: `signIn`, `signOut`, `signInWithGoogle`, `requestTrade`, `tradeMessage`, `submitProposal`, `proposalSent`, `languageLabel`, `themeLabel`, `publicCatalogue`, `exportCollection`; re-run `flutter gen-l10n`

**Checkpoint**: Viewer can browse read-only and submit a trade proposal; admin can toggle
public catalogue and export collection; anonymous browse works when catalogue is public
(ratings and notes not visible).

---

## Phase 7: Polish & Deploy

**Purpose**: Quality gates, release build, smoke test.

- [x] T057 Run `flutter analyze` — fix all warnings to zero (constitutional gate I)
- [x] T058 [P] Run Security Rules tests (`cd firestore-rules-tests && npm test`) — fix any failures; all 17 scenarios from `contracts/firestore-security.md` must pass
- [x] T059 [P] Run `flutter test` — verify all service unit tests pass; check coverage of `TeaBagService`, `AuthService`, `StorageService` is ≥ 80 %
- [x] T060 Run `dart run scripts/seed.dart` against Emulator — verify all 47 photos from `photos/` are created with correct brand/name parsing; manually verify 5 named files have richer metadata
- [x] T061 Manual smoke test (admin): launch app → seed collection loads in grid → filter to "Green" → search "Dilmah" → open detail → fullscreen photo → edit name → save → delete with confirmation → add new bag with camera → entry appears in grid
- [x] T062 Manual smoke test (viewer): sign in as viewer → no FAB → open detail → tap "Request Trade" → fill message → submit → verify Firestore document created → sign out → toggle public catalogue as admin → sign out → browse as anonymous → verify ratings not visible
- [x] T063 Build Android release APK: configure signing in `android/app/build.gradle`; run `flutter build apk --release`; install on physical device and verify core flows work
- [x] T064 [P] Write widget test for `CollectionScreen` in `test/features/collection/collection_screen_test.dart` — pump screen with fake `collectionStreamProvider` emitting 3 items; assert grid renders 3 `TeaBagCard` widgets; assert `EmptyState` renders when stream emits empty list; assert FAB visible for admin, hidden for viewer (constitution Principle II)
- [x] T065 [P] Write widget test for `AddEditScreen` in `test/features/add_edit/add_edit_screen_test.dart` — pump screen in add mode; assert Save button disabled when name and brand are empty; assert Save button enabled after filling name + brand; pump in edit mode with a pre-populated `TeaBag`; assert all fields display existing values (constitution Principle II)

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately
- **Foundational (Phase 2)**: Depends on Phase 1 completion — **BLOCKS all user stories**
- **US1 (Phase 3)**: Depends on Phase 2 — no dependency on US2/US3/US5
- **US2 (Phase 4)**: Depends on Phase 2 — no dependency on US1 (can run in parallel with US1 if staffed)
- **US3 (Phase 5)**: Depends on US2 (AddEditScreen already exists; edit mode extends it)
- **US5 (Phase 6)**: Depends on Phase 2 — no dependency on US1/US2/US3 (can start after foundational)
- **Polish (Phase 7)**: Depends on all desired user stories being complete

### User Story Dependencies

- **US1 (P1)**: Can start after Phase 2 — no US dependencies
- **US2 (P2)**: Can start after Phase 2 — no US dependencies (parallel with US1)
- **US3 (P3)**: Depends on US2 (AddEditScreen) — sequential after US2
- **US5 (P5)**: Can start after Phase 2 — no US dependencies (parallel with US1 + US2)

### Within Each User Story

- Models → Services → Screen → GoRouter wire-up → ARB strings → Checkpoint

### Parallel Opportunities

- T002, T006, T007 (setup) can run in parallel
- T011 (CI) can run in parallel with T012, T013 (Security Rules)
- T015, T016, T017, T018, T019 (foundational) — T015 + T016 + T019 parallel; T017 after T015; T018 last
- T020–T033 (US1): T021, T022, T024, T025, T026, T029, T032 are all [P] — parallel after T020
- T034 (StorageService) can run in parallel with T035 (TeaBagService.add)

---

## Implementation Strategy

### Sprint 1 MVP (US1 only — ~1 week after foundation)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational — **STOP until complete**
3. Complete Phase 3: US1 (Browse Collection)
4. **VALIDATE**: Seed data visible in grid; text search works offline; Security Rules tests pass
5. Demo the working catalog

### Sprint 2 MVP (US2 + US3 — ~1 week)

6. Complete Phase 4: US2 (Add Tea Bag)
7. Complete Phase 5: US3 (Edit/Delete)
8. **VALIDATE**: Full admin CRUD loop works end-to-end

### Sprint 3 MVP (US5 + Deploy — ~1 week)

9. Complete Phase 6: US5 (Viewer + Trade + Deploy)
10. Complete Phase 7: Polish & Release build
11. **RELEASE**: Android APK installable on device

---

## Notes

- [P] tasks = different files, no incomplete-task dependencies — safe to parallelize
- Story label [USn] maps tasks to spec.md user stories for traceability
- US4 (LLM Search & Recommendations) is NOT in this file — see plan.md v1.1 phase
- Each phase checkpoint is independently demonstrable
- Commit after each task or logical group
- Run `flutter analyze` after each session; do not accumulate warnings
