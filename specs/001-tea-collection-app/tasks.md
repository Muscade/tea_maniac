---
description: "Task list — Tea Bag Collection Manager (MVP Sprints 1–3 + v1 Sprint 4)"
---

# Tasks: Tea Bag Collection Manager — MVP + v1

**Input**: Design documents from `specs/001-tea-collection-app/`

**Prerequisites**: plan.md ✅ spec.md ✅ research.md ✅ data-model.md ✅ contracts/ ✅

**Scope**: MVP (Sprints 1–3, Android) + v1 (Sprint 4: AI autofill, trade inbox, user management,
reference data). US4 (LLM Search) and iOS/Web deferred to v1.1+.
See plan.md for v1.1 / v2 phases.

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

---

---

# v1 — Sprint 4: AI Autofill + Trade Inbox + User Management + Reference Data

**Prerequisites**: All MVP tasks (T001–T065) complete ✅

**New dependencies added in v1**:
- Flutter: `cloud_functions` package
- Cloud Functions: `firebase-functions` v2, `firebase-admin`, `@anthropic-ai/sdk` (Node.js 20, TypeScript)

---

## Phase 8: Cloud Functions Setup

**Purpose**: Initialize the `functions/` directory, wire Cloud Functions into Firebase config, and add
the Flutter `cloud_functions` package. Precondition for all v1 features.

- [x] T066 Initialize `functions/` Cloud Functions project: `cd functions && npm init -y`; set `"main": "lib/index.js"` and `"engines": {"node": "20"}` in `package.json`; install runtime deps `npm i firebase-admin firebase-functions @anthropic-ai/sdk`; install dev deps `npm i -D typescript @types/node ts-jest jest @types/jest`; create `functions/tsconfig.json` (target ES2020, module commonjs, outDir lib, rootDir src, strict true); create `functions/src/index.ts` with an empty export; add `"build": "tsc"` and `"test": "jest"` scripts; verify `npm run build` succeeds
- [x] T067 [P] Add `cloud_functions: ^4.x` to `pubspec.yaml`; run `flutter pub get`; verify `flutter analyze` still zero warnings
- [x] T068 [P] Update `firebase.json` — add `"functions": {"source": "functions"}` section; add `"functions"` emulator entry on port 5001 in the `emulators` block; update `.github/workflows/flutter-ci.yml` to include `npm run build` in `functions/` before `firebase emulators:start --only firestore,storage,auth,functions`
- [x] T069 [P] Document `ANTHROPIC_API_KEY` secret setup in `specs/001-tea-collection-app/quickstart.md` §8 (already exists as placeholder) — add: (1) `firebase functions:secrets:set ANTHROPIC_API_KEY` command; (2) local emulator `.env.local` file at `functions/.env.local` with `ANTHROPIC_API_KEY=<test-key-for-emulator>` (add to `.gitignore`); update `firebase.json` functions config to declare `"secretEnvironmentVariables": [{"key": "ANTHROPIC_API_KEY"}]`

**Checkpoint**: `npm run build` passes in `functions/`; `firebase emulators:start --only firestore,storage,auth,functions` starts all four emulators without error; Flutter app still compiles.

---

## Phase 9: Foundational — Shared Cloud Functions Code

**Purpose**: Common types, Firebase Admin init, auth helper, and Flutter FunctionsService that all
v1 user story phases depend on.

**⚠ CRITICAL**: Complete before Phase 10+.

- [x] T070 Create shared TypeScript types in `functions/src/types.ts` — export interfaces: `AutoFillRequest { photoBase64: string; locale: "ru" | "en" }`, `AutoFillResponse { name: string | null; brand: string | null; teaType: string | null; country: string | null; tags: string[]; notes: string | null; confidence: "high" | "medium" | "low" }`, `SetRoleRequest { targetUid: string; role: "admin" | "viewer" }`; export type `FunctionsError = { code: string; message: string }`
- [x] T071 [P] Create Firebase Admin initializer in `functions/src/utils/firebase_admin.ts` — call `admin.initializeApp()` once; export `const db = admin.firestore()` and `const auth = admin.auth()`; import and re-export in `functions/src/index.ts` to ensure initialization runs at cold start
- [x] T072 [P] Create auth helper in `functions/src/utils/auth_helpers.ts` — export `async function requireAdmin(uid: string | undefined): Promise<void>` — if `uid` is undefined throws `new HttpsError("unauthenticated", "Authentication required")`; queries `db.collection("admins").doc(uid).get()` — if document does not exist throws `new HttpsError("permission-denied", "Admin access required")`
- [x] T073 [P] Create `FunctionsService` in `lib/services/functions_service.dart` — initialize `FirebaseFunctions.instance` (pointing to emulator when `AppConfig.useEmulator`); expose `Future<AutoFillResult?> callAutoFill({ required String photoBase64, required String locale })` — calls `llmAutoFill` callable with 5 s client timeout via `Future.any`; returns `null` on timeout (caller shows fallback); rethrows `FirebaseFunctionsException` for other errors; expose `Future<void> callSetUserRole({ required String targetUid, required String role })` — calls `setUserRole` callable
- [x] T074 [P] Create `AutoFillResult` model in `lib/models/auto_fill_result.dart` — fields: `name` (String?), `brand` (String?), `teaType` (String?), `country` (String?), `tags` (List<String>), `notes` (String?), `confidence` (AutoFillConfidence enum: high/medium/low); `factory AutoFillResult.fromJson(Map<String, dynamic> json)` with null-safe parsing; `copyWith`

**Checkpoint**: `functions/src/index.ts` compiles; `FunctionsService` compiles in Flutter; `flutter analyze` zero warnings.

---

## Phase 10: User Story 2 — AI Autofill (Priority: P2) 🎯 v1 Core

**Goal**: Admin selects a photo on the Add screen and taps "Fill with AI"; the `llmAutoFill` Cloud
Function (`claude-haiku-4-5-20251001`) analyses the image and returns suggested brand, name, type,
country, tags, and notes as pre-populated editable fields. A 5 s client-side timeout shows a manual
fallback snackbar.

**Independent Test**: On the Add screen, select a real tea bag photo → tap "Fill with AI" → verify
fields are pre-populated from Claude's response → edit one field → save → verify entry appears in
grid. Then: mock function to delay >5 s → verify timeout snackbar is shown and form is still
fully editable.

### Implementation for User Story 2

- [x] T075 [US2] Implement `llmAutoFill` HTTPS Callable in `functions/src/llm/autofill.ts` — `export const llmAutoFill = onCall({ secrets: ["ANTHROPIC_API_KEY"] }, async (request) => { await requireAdmin(request.auth?.uid); const { photoBase64, locale } = request.data as AutoFillRequest; if (!photoBase64) throw new HttpsError("invalid-argument", "photoBase64 required"); const client = new Anthropic({ apiKey: process.env.ANTHROPIC_API_KEY }); const ac = new AbortController(); const timer = setTimeout(() => ac.abort(), 8000); try { const msg = await client.messages.create({ model: "claude-haiku-4-5-20251001", max_tokens: 512, messages: [{ role: "user", content: [{ type: "image", source: { type: "base64", media_type: "image/jpeg", data: photoBase64 } }, { type: "text", text: "Analyse this tea bag packaging. Reply ONLY with valid JSON (no markdown): {\"name\": string|null, \"brand\": string|null, \"teaType\": \"black\"|\"green\"|\"white\"|\"oolong\"|\"pu_erh\"|\"herbal\"|\"fruit\"|\"rooibos\"|\"other\"|null, \"country\": string|null, \"tags\": string[], \"notes\": string|null, \"confidence\": \"high\"|\"medium\"|\"low\"}. Language for text values: " + locale }] }] }, { signal: ac.signal }); clearTimeout(timer); const json = JSON.parse((msg.content[0] as { text: string }).text); return json as AutoFillResponse; } catch (e: unknown) { if ((e as Error).name === "AbortError") throw new HttpsError("deadline-exceeded", "Analysis timed out"); throw new HttpsError("internal", String(e)); } })` — export `llmAutoFill` in `functions/src/index.ts`
- [x] T076 [P] [US2] Write Jest unit test for `llmAutoFill` in `functions/src/llm/autofill.test.ts` — mock `@anthropic-ai/sdk` (`jest.mock`) and `../utils/auth_helpers`; test: (a) undefined auth uid → `unauthenticated` error; (b) non-admin uid → `permission-denied` error; (c) missing `photoBase64` → `invalid-argument` error; (d) valid admin + photo → returns parsed `AutoFillResponse` object; (e) Anthropic abort → `deadline-exceeded` error; run `npm test` in `functions/` and verify all 5 pass
- [x] T077 [US2] Wire AI autofill into `AddEditScreen` in `lib/features/add_edit/add_edit_screen.dart` — add `bool _isAutoFilling = false` state; add `_autoFill()` async method: convert selected `File` to base64, call `FunctionsService.callAutoFill()`, on `AutoFillResult` response populate all matching controllers and `setState`, on `null` (timeout) show `ScaffoldMessenger` snackbar with `l10n.aiAutofillTimeout`; on `FirebaseFunctionsException` with `UNAVAILABLE` code show `l10n.aiAutofillOffline`; on other exception show `l10n.aiAutofillError`; always `setState(() => _isAutoFilling = false)`; add `FilledButton.icon(icon: Icon(Icons.auto_awesome), label: Text(l10n.aiAutofillButton))` below `ImagePickerWidget` — visible when `_selectedFile != null && isAdmin && !_isAutoFilling`; show `LinearProgressIndicator` when `_isAutoFilling`
- [x] T078 [P] [US2] Add ARB strings in `lib/core/l10n/app_ru.arb` and `app_en.arb`: `aiAutofillButton` ("Fill with AI" / "Заполнить с AI"), `aiAnalysing` ("Analysing…" / "Анализирую…"), `aiAutofillSuccess` ("Fields pre-filled — review and edit" / "Поля заполнены — проверьте и отредактируйте"), `aiAutofillTimeout` ("AI timed out — please fill in manually" / "AI не ответил — заполните вручную"), `aiAutofillOffline` ("AI requires connectivity" / "AI требует подключения к сети"), `aiAutofillError` ("AI error — please fill in manually" / "Ошибка AI — заполните вручную"); re-run `flutter gen-l10n`

**Checkpoint**: Admin can add a tea bag, select photo, tap "Fill with AI" → fields auto-populated and editable; 5 s timeout toast shown; offline error message shown when no connectivity.

---

## Phase 11: User Story 5 — Trade Proposal Inbox + User Management (Priority: P5)

**Goal**: Admin sees an unread-proposal badge on the CollectionScreen, opens `ProposalsListScreen`
to review proposals with colour-coded status, can update status and add an admin reply. Admin can
also manage user roles from a new `UserManagementScreen`.

**Independent Test**: Sign in as viewer → submit trade proposal → sign in as admin → verify unread
badge shows "1" → open proposals list → update status to "Accepted", enter reply → sign in as viewer
→ verify status shows "Accepted" and reply is visible. In admin Settings → User Management →
promote a viewer account → sign in as that account → verify admin FAB visible.

### Implementation for User Story 5

- [x] T079 [US5] Implement `onTradeProposal` Firestore trigger in `functions/src/triggers/on_trade_proposal.ts` — `export const onTradeProposal = onDocumentCreated("/trade_proposals/{proposalId}", async (event) => { const adminsSnap = await db.collection("admins").get(); const updates = adminsSnap.docs.map(doc => db.collection("users").doc(doc.id).set({ unreadProposalCount: FieldValue.increment(1) }, { merge: true }) ); await Promise.all(updates); })` — import `FieldValue` from `firebase-admin/firestore`; export in `functions/src/index.ts`
- [x] T080 [P] [US5] Update `TradeProposal` model in `lib/models/trade_proposal.dart` — add `adminReply` (String?), `status` (TradeProposalStatus enum: pending/accepted/declined/counterOffered), `readByAdmin` (bool, default false), `updatedAt` (DateTime?); update `fromJson` (parse `status` string to enum with fallback to pending, parse `updatedAt` Timestamp to DateTime); update `toJson` (serialize enum as string)
- [x] T081 [US5] Implement `setUserRole` HTTPS Callable in `functions/src/auth/set_role.ts` — `export const setUserRole = onCall(async (request) => { await requireAdmin(request.auth?.uid); const { targetUid, role } = request.data as SetRoleRequest; const user = await auth.getUser(targetUid); if (role === "admin") { await db.collection("admins").doc(targetUid).set({ uid: targetUid, email: user.email ?? "", createdAt: Timestamp.now() }); } else { await db.collection("admins").doc(targetUid).delete(); } return { success: true }; })` — export in `functions/src/index.ts`
- [x] T082 [US5] Upgrade `ProposalsListScreen` in `lib/features/trade/proposals_list_screen.dart` — convert to `StreamBuilder<List<TradeProposal>>` from Firestore `/trade_proposals` ordered by `createdAt desc`; each `ListTile` shows sender name, target tea name, date, and status badge (`Container` with coloured background: pending=amber, accepted=green, declined=red, counterOffered=blue); trailing `IconButton(icon: Icon(Icons.edit))` opens `showDialog` with `DropdownButton<TradeProposalStatus>` and `TextField` for admin reply (max 500 chars); on "Save" calls `TradeProposalService.updateStatus()`; on tile open calls `TradeProposalService.markRead()` to set `readByAdmin: true`; show existing `adminReply` text in a `Text` widget below message
- [x] T083 [P] [US5] Add `TradeProposalService.updateStatus(String proposalId, TradeProposalStatus status, {String? adminReply})` and `TradeProposalService.markRead(String proposalId)` in `lib/services/trade_proposal_service.dart` — `updateStatus` writes `{ status: status.name, adminReply, readByAdmin: true, updatedAt: Timestamp.now() }` with merge; `markRead` writes `{ readByAdmin: true }` with merge
- [x] T084 [P] [US5] Create `AppUser` model in `lib/models/app_user.dart` — fields: `id` (String), `email` (String), `displayName` (String), `role` (String), `isActive` (bool), `unreadProposalCount` (int, default 0); `fromJson`/`toJson`
- [x] T085 [P] [US5] Create `UserService` in `lib/services/user_service.dart` — `Stream<List<AppUser>> getAll()` from `/users` collection ordered by `email`; `Future<void> resetUnreadProposals(String uid)` writes `{ unreadProposalCount: 0 }` to `/users/{uid}` with merge; expose `unreadProposalCountProvider` as `StreamProvider<int>` reading `/users/{currentUid}.unreadProposalCount`
- [x] T086 [US5] Add unread proposal badge to `CollectionScreen` in `lib/features/collection/collection_screen.dart` — create `unreadProposalCountProvider` (StreamProvider watching `UserService` stream for current user's `unreadProposalCount`); wrap the existing proposals `IconButton` in `Badge(label: Text(count.toString()), isLabelVisible: count > 0, child: IconButton(...))`; on `ProposalsListScreen` navigate call `UserService.resetUnreadProposals(currentUid)` after returning
- [x] T087 [US5] Create `UserManagementScreen` in `lib/features/settings/user_management_screen.dart` — admin-only; `StreamBuilder<List<AppUser>>` from `UserService.getAll()`; each `ListTile` shows `displayName`, `email`, and role `Chip` (admin=purple, viewer=teal); trailing `TextButton`: "Grant Admin" (visible if role != admin) / "Revoke Admin" (visible if role == admin, disabled if uid == currentUserUid); on tap calls `FunctionsService.callSetUserRole()` with loading state; success snackbar; navigate from `SettingsScreen`
- [x] T088 [P] [US5] Add GoRouter route `/settings/users` for `UserManagementScreen` in `lib/core/router/router.dart`; add "User Management" `ListTile` in `SettingsScreen` admin section (wrapped in `Consumer` checking `isAdminProvider`)
- [x] T089 [P] [US5] Add ARB strings: `userManagement`, `grantAdmin`, `revokeAdmin`, `unreadProposals`, `proposalStatusPending`, `proposalStatusAccepted`, `proposalStatusDeclined`, `proposalStatusCounterOffered`, `updateProposalStatus`, `adminReplyLabel`, `adminReplyHint`, `proposalUpdated`; re-run `flutter gen-l10n`

**Checkpoint**: Admin sees unread badge; proposal list shows coloured status badges; admin can update status + add reply; viewer sees updated status; user management screen shows all users and allows role changes.

---

## Phase 12: User Story 3 — Reference Data CRUD (Priority: P3)

**Goal**: Admin manages brands and tags as Firestore collections; brand autocomplete in `AddEditScreen`
draws from `/brands`; deletion is blocked (with usage count) when entries are in use.

**Independent Test**: Admin opens Settings → Reference Data → adds brand "Oolong Masters" → navigates
to Add form → types "Oo" in brand field → verifies "Oolong Masters" appears in autocomplete → saves
tea bag with that brand → returns to Reference Data → tries to delete "Oolong Masters" → verifies
warning "1 tea bag uses this brand".

### Implementation for User Story 3

- [x] T090 [P] [US3] Create `Brand` model in `lib/models/brand.dart` — fields: `id` (String), `name` (String), `country` (String?), `website` (String?), `notes` (String?); `fromJson`/`toJson`/`copyWith`; create `Tag` model in `lib/models/tag.dart` — fields: `id` (String), `name` (String), `colorHex` (String?); `fromJson`/`toJson`/`copyWith`
- [x] T091 [P] [US3] Create `BrandService` in `lib/services/brand_service.dart` — `Stream<List<Brand>> getAll()` from `/brands` ordered by `name`; `Future<Brand> add(Brand b)` writes to `/brands` auto-id; `Future<void> update(Brand b)`; `Future<void> delete(String id)` — first fetches all `tea_bags` and counts where `brand == b.name` (case-insensitive); if count > 0 throws `BrandInUseException(int count)` defined in same file; otherwise deletes the document
- [x] T092 [P] [US3] Create `TagService` in `lib/services/tag_service.dart` — same CRUD pattern as `BrandService`; `delete` checks `/tea_bags` where `tags array-contains tag.name`; throws `TagInUseException(int count)` if count > 0
- [x] T093 [US3] Create reference data providers in `lib/features/settings/reference_providers.dart` — `brandsProvider` (StreamProvider<List<Brand>> wrapping `BrandService.getAll()`); `tagsProvider` (StreamProvider<List<Tag>> wrapping `TagService.getAll()`)
- [x] T094 [US3] Create `ReferenceDataScreen` in `lib/features/settings/reference_data_screen.dart` — admin-only; `DefaultTabController(length: 2)` with tabs "Brands" and "Tags"; **Brands tab**: `ListView` from `brandsProvider`; each tile shows `name` and optional `country`; tap → `showDialog` for edit (name, country, website, notes `TextField`s); swipe-to-dismiss → `showDialog` for confirm → calls `BrandService.delete()` → on `BrandInUseException` shows error snackbar "Used by {count} tea bags — cannot delete"; FAB → add dialog; **Tags tab**: same pattern with name + optional color indicator; uses `TagService`
- [x] T095 [P] [US3] Update `AddEditScreen` brand field in `lib/features/add_edit/add_edit_screen.dart` — replace `TextField` with `Autocomplete<Brand>`: `optionsBuilder: (v) => (ref.read(brandsProvider).value ?? []).where((b) => b.name.toLowerCase().contains(v.text.toLowerCase()))`; `displayStringForOption: (b) => b.name`; `onSelected: (b) => _brandController.text = b.name`; free-text entry still allowed (no autocomplete match → typed text used as-is)
- [x] T096 [P] [US3] Update Firestore Security Rules in `firestore.rules` — add rules for `/brands/{id}` (read: `isViewer()`, write: `isAdmin()`) and `/tags/{id}` (read: `isViewer()`, write: `isAdmin()`)
- [x] T097 [P] [US3] Add Firestore Security Rules tests for `/brands` and `/tags` in `firestore-rules-tests/rules.test.js` — add test cases: admin read `/brands` ✅; admin write `/brands` ✅; viewer read `/brands` ✅; viewer write `/brands` ❌; anonymous read `/brands` ❌; same 5 scenarios for `/tags`; run `npm test` and verify all pass
- [x] T098 [P] [US3] Seed initial brands and tags in `scripts/seed.dart` — in production mode, write seed brands (`Dilmah`, `Twinings`, `Ahmad Tea`, `Lipton`, `Basilur`, `Greenfield`) and seed tags (`black`, `green`, `herbal`, `oolong`, `rooibos`, `white`, `organic`, `loose`) to Firestore `/brands` and `/tags` collections (skip if document with same name already exists)
- [x] T099 [P] [US3] Add GoRouter route `/settings/reference` for `ReferenceDataScreen`; add "Reference Data" `ListTile` in `SettingsScreen` admin section (below "User Management")
- [x] T100 [P] [US3] Add ARB strings: `referenceData`, `brandsTab`, `tagsTab`, `addBrand`, `editBrand`, `deleteBrand`, `brandInUse` (with placeholder for count), `addTag`, `editTag`, `deleteTag`, `tagInUse` (with placeholder for count), `brandName`, `brandCountry`, `brandWebsite`, `tagName`, `tagColor`; re-run `flutter gen-l10n`

**Checkpoint**: Admin can add/edit/delete brands and tags from Settings; brand autocomplete on Add form; deletion blocked with usage count; Security Rules tests all pass.

---

## Phase 13: Polish & Deploy (v1)

**Purpose**: Quality gates, Cloud Functions deployment, v1 release build.

- [x] T101 Run `flutter analyze` — fix all v1 code additions to zero errors and zero warnings (constitutional gate I)
- [x] T102 [P] Run `flutter test` — all widget + unit tests pass; coverage of `TeaBagService`, `AuthService`, `StorageService`, `FunctionsService` is ≥ 80 %
- [x] T103 [P] Run `npm run build` in `functions/` — TypeScript compiles without errors
- [x] T104 [P] Run `npm test` in `functions/` — all Cloud Function unit tests pass (llmAutoFill test suite from T076)
- [x] T105 [P] Run Security Rules tests (`cd firestore-rules-tests && npm test`) — all original 17 scenarios + 10 new `/brands` and `/tags` scenarios pass
- [x] T106 Manual smoke — AI autofill (admin): Add screen → select photo → tap "Fill with AI" → verify fields pre-populated → edit one field → save → verify entry in grid with AI-suggested data
- [x] T107 [P] Manual smoke — trade inbox (admin + viewer): Viewer submits proposal → admin sees unread badge (count 1) → opens ProposalsListScreen → updates status "Accepted" + enters reply → verify badge resets to 0 → sign in as viewer → open `TradeProposalScreen` own proposals → verify "Accepted" status and reply visible
- [x] T108 [P] Manual smoke — user management: Admin opens Settings → User Management → promotes test viewer account → signs out → signs in as that account → verifies admin FAB visible in CollectionScreen
- [x] T109 [P] Manual smoke — reference data: Admin adds brand "Test Brand" → verifies autocomplete on Add screen → creates tea bag with "Test Brand" → tries to delete "Test Brand" → verifies warning with count; adds tag "specialty" → verifies available in tag suggestions
- [x] T110 [P] Deploy Cloud Functions: `npm run build` in `functions/`; `firebase deploy --only functions`; verify `llmAutoFill`, `setUserRole`, `onTradeProposal` appear in Firebase Console; test `llmAutoFill` via console with a sample base64 JPEG; verify `ANTHROPIC_API_KEY` secret is bound correctly

---

## v1 Dependencies & Execution Order

### Phase Dependencies (v1)

- **Cloud Functions Setup (Phase 8)**: Depends on all MVP phases complete — start immediately after MVP
- **Foundational CF (Phase 9)**: Depends on Phase 8 completion — BLOCKS all v1 user story phases
- **US2 AI Autofill (Phase 10)**: Depends on Phase 9 — no dependency on Phase 11/12
- **US5 Trade + Users (Phase 11)**: Depends on Phase 9 — can run in parallel with Phase 10
- **US3 Reference Data (Phase 12)**: Depends on Phase 9 — can run in parallel with Phase 10/11
- **Polish (Phase 13)**: Depends on all desired v1 phases complete

### Parallel Opportunities (v1)

- T067, T068, T069 (setup) parallel after T066
- T071, T072, T073, T074 (foundational) parallel after T070
- T076, T077, T078 parallel within US2 after T075
- T080, T083, T084, T085, T088, T089 parallel within US5 after T079
- T090, T091, T092 parallel within US3 (models + services)
- Phase 10, 11, 12 can run in parallel once Phase 9 is complete

---

## v1 Implementation Strategy

### Sprint 4 — v1 Delivery

1. Complete Phase 8: Cloud Functions Setup
2. Complete Phase 9: Foundational CF — **STOP until complete**
3. Complete Phase 10: US2 AI Autofill
4. **VALIDATE**: AI autofill works end-to-end against emulator; timeout handled gracefully
5. Complete Phase 11: US5 Trade Inbox + User Management
6. Complete Phase 12: US3 Reference Data CRUD
7. Complete Phase 13: Polish & Deploy
8. **RELEASE**: v1 Cloud Functions deployed; Android APK updated




