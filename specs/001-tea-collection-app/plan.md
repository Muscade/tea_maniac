# Implementation Plan: Tea Bag Collection Manager

**Branch**: `001-tea-collection-app` | **Date**: 2026-05-16 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-tea-collection-app/spec.md`

---

## Summary

Cross-platform tea bag collection app (Flutter + Firebase). The plan is divided into a lean
**MVP** targeting Android only, followed by **v1** (AI autofill + trade proposals + roles),
**v1.1** (offline photo queue + thumbnail pipeline), and **v2** (iOS + Web + LLM search +
recommendations).

MVP goal: **"photo → card → manual fields → catalog → search → browse → edit"** — a working
personal catalog before any AI, offline-sync, or social layer.

---

## MVP Scope

### Included in MVP (Android only)

| Area | What's in |
|------|-----------|
| Platform | Android (API 21+) |
| Auth | Firebase Auth — email/password + Google Sign-In |
| Roles | `/admins/{uid}` collection check in Security Rules (no Custom Claims) |
| Data | Single Firestore collection `tea_bags/{id}` with free-text brand/country fields |
| Photos | Camera capture → `flutter_image_compress` (≤ 500 KB) → Firebase Storage → single `imageUrl`; **no thumbnail Cloud Function** |
| Catalog | `GridView.builder` (2 columns), detail screen, sorting by newest/name/brand/rating |
| Filters | Tea type, minimum rating |
| Text search | `searchTokens` array in Firestore — offline via Firestore cache |
| CRUD | Add / edit / delete for admin; read-only for viewer |
| State mgmt | Plain `flutter_riverpod` (no code-gen, no `build_runner`) |
| Architecture | Flat: `models/` + `services/` + `features/` + `shared/` |
| Localization | ru/en ARB from day one (constitutional N7; low effort) |
| Connectivity | Metadata browse + text search offline (Firestore cache); photo upload requires connectivity |
| Viewer access | Read-only catalog; basic trade proposal form (button + message → Firestore record; no admin inbox in MVP) |
| Testing | Security Rules tests (all roles); domain service unit tests |

### Deferred (post-MVP)

| Feature | Target |
|---------|--------|
| AI autofill (`llmAutoFill` via Cloud Function + Haiku) | v1 |
| Trade proposal admin inbox + unread counter | v1 |
| Full reference data CRUD (brands, types, tags collections) | v1 |
| User management screen | v1 |
| Thumbnail Cloud Function (`sharp`) | v1.1 |
| Offline photo upload queue (Hive + `OfflineSyncService`) | v1.1 |
| Shimmer loaders, Hero animations, staggered grid | polish |
| LLM semantic search (`llmSearch` via Sonnet) | v1.1 |
| Collection recommendations (`llmRecommend` via Sonnet) | v2 |
| iOS support | v1.1 |
| Web support | v2 |
| Custom Claims role management | v1.1 |
| Riverpod code-gen (`riverpod_annotation`) | v1.1 |
| `domain/use_cases/` + `domain/entities/` layer | v1.1 |

---

## Technical Context

**Language/Version**: Dart 3.x — Flutter 3.x (stable channel)

**Primary Dependencies (MVP)**:
- State management: `flutter_riverpod` 2.x (plain providers, no code-gen)
- Navigation: `go_router` 13.x
- Firebase: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`
- Images: `image_picker`, `flutter_image_compress`, `cached_network_image`
- UI: `flutter_staggered_grid_view` deferred → plain `GridView.builder`
- i18n: `flutter_localizations` + `intl`, ARB files (ru, en)

**Post-MVP additions (v1)**:
- `cloud_functions` (for AI autofill Cloud Function)
- `@anthropic-ai/sdk` server-side (Cloud Functions, Node.js 20, TypeScript)

**Post-MVP additions (v1.1)**:
- `hive_flutter` (offline photo queue)
- `riverpod_annotation` + `build_runner` (code-gen)

**Storage**:
- Firestore (offline persistence always enabled — covers browse + text search offline)
- Firebase Storage (single compressed `imageUrl` per tea bag; no thumbnail in MVP)

**Testing**:
- `flutter_test` + `mocktail` — service unit tests
- `@firebase/rules-unit-testing` + Firebase Emulator — Security Rules

**Target Platform (MVP)**: Android (API 21+)

**Target Platform (v1.1+)**: iOS 15+

**Target Platform (v2)**: Web (Chrome / Safari / Firefox)

**Performance Goals (MVP)**:
- 60 fps scroll with 200+ cards (standard `GridView.builder`, `cached_network_image`)
- Photo compressed to ≤ 500 KB before upload
- Text search ≤ 300 ms (Firestore offline cache)

**Constraints**:
- Photo upload requires connectivity (no offline photo queue in MVP)
- Metadata browse + text search work offline (Firestore cache)
- Anthropic API key deferred to v1 (no LLM in MVP)

**Scale/Scope**: 50–500 tea bags; 1 admin; up to ~20 viewers

---

## Constitution Check

*GATE: MVP intentionally deviates from two non-negotiable constraints. Deviations are
time-boxed and resolved in v1/v1.1.*

| Principle / Constraint | MVP Status | Justification / Resolution |
|------------------------|-----------|---------------------------|
| I. Code Quality | ✅ Pass | `flutter analyze` zero warnings in CI; simplified architecture still enforces service/feature separation |
| II. Testing Standards | ✅ Pass | Security Rules tests all roles; service unit tests ≥ 80 % domain coverage |
| III. UX Consistency | ✅ Pass | Mobile-first; ≤ 4 taps to add; photo-centric grid; ru/en ARB |
| IV. Performance | ✅ Pass | 60 fps with standard `GridView`; ≤ 500 KB compression; ≤ 300 ms offline search |
| N1 — Android + iOS + Web | ⚠ Partial | **MVP = Android only.** Single Flutter codebase retained; iOS added in v1.1, Web in v2. N1 fully satisfied at v2. |
| N2 — Firestore only | ✅ Pass | No alternative backend |
| N3 — Offline browse | ✅ Pass | Firestore offline persistence covers browse + text search |
| N4 — Photos ≤ 500 KB | ✅ Pass | `flutter_image_compress` enforced in `StorageService.uploadPhoto()` |
| N5 — Roles at Rules level | ⚠ Partial | **MVP uses `/admins/{uid}` collection check in Security Rules** (no Custom Claims). Operationally simpler; roles still enforced at Rules level, not client-only. Custom Claims added in v1.1. |
| N6 — API key server-side | ✅ Pass | No LLM in MVP; when added in v1, key stays in Firebase Functions Secrets |
| N7 — ARB localization | ✅ Pass | ARB files from day one; no hardcoded strings |

**N1 and N5 deviations are documented and time-boxed.** No Complexity Tracking entry required
because the simplifications are reductions, not additions.

---

## Project Structure

### Documentation (this feature)

```text
specs/001-tea-collection-app/
├── plan.md              # This file
├── research.md          # Technology decisions + MVP rationale
├── data-model.md        # Firestore schema (MVP simplified)
├── quickstart.md        # Local dev setup
├── contracts/
│   ├── cloud-functions.md    # MVP: llmAutoFill (v1); full suite (v1.1+)
│   └── firestore-security.md # Security rules logic
└── tasks.md             # Created by /speckit-tasks
```

### Source Code — MVP (Android)

```text
lib/
├── main.dart
├── app.dart                    # MaterialApp, GoRouter, providers
├── core/
│   ├── constants/              # app_colors.dart, tea_types.dart (local enum list)
│   ├── l10n/                   # app_ru.arb, app_en.arb + generated
│   ├── router/                 # router.dart — all GoRouter named routes
│   └── theme/                  # app_theme.dart — Material 3 warm tea palette
├── models/
│   ├── tea_bag.dart            # freezed data class + fromJson/toJson
│   └── trade_proposal.dart
├── services/
│   ├── auth_service.dart       # FirebaseAuth wrapper + role check
│   ├── tea_bag_service.dart    # Firestore CRUD + searchTokens generation
│   └── storage_service.dart    # compress + upload → returns imageUrl
├── features/
│   ├── collection/             # CollectionScreen, TeaBagCard
│   ├── add_edit/               # AddEditScreen (single scroll form, not stepper)
│   ├── detail/                 # DetailScreen
│   ├── search/                 # SearchScreen (text only in MVP)
│   ├── trade/                  # TradeProposalScreen (viewer: form only)
│   └── settings/               # SettingsScreen (language, theme)
└── shared/
    └── widgets/                # RatingStars, TagChip, EmptyState, LoadingIndicator

firestore.rules
firestore.indexes.json
storage.rules
scripts/
└── seed.dart                   # One-time seed from photos/
```

### Post-MVP additions (v1 / v1.1)

```text
# v1
functions/
├── src/llm/autofill.ts         # claude-haiku-4-5 autofill Cloud Function
└── package.json

# v1.1 (additive — no existing file changes required)
lib/
├── domain/
│   ├── entities/               # Pure business objects
│   └── use_cases/              # Business logic extracted from services
└── services/
    └── offline_sync_service.dart  # Hive photo queue

# v2
# No new directories; web is a Flutter build target, not a separate codebase
```

**Structure Decision**: Flat service-based layout for MVP. The `domain/` layer is added
in v1.1 once business logic accumulates enough complexity to justify it. Adding it then
is an internal refactor — no public contracts change.

---

## Implementation Phases

### MVP — Sprint 1: Foundation (1 week)

- Flutter project scaffold (`flutter create`), GitHub repo, `.gitignore`
- Firebase project: Firestore + Storage + Auth (email/password + Google)
- `flutterfire configure` → `firebase_options.dart`
- GoRouter setup with placeholder routes
- Material 3 theme (warm tea palette)
- ARB files: `app_ru.arb` + `app_en.arb` (key structure, basic strings)
- GitHub Actions: `flutter analyze` + `flutter test` on every PR
- Firebase Emulator Suite configured (`firebase emulators:start`)
- Firestore Security Rules (MVP: `/admins/{uid}` pattern) + rules tests

**Done when**: `flutter run -d android` opens the app; CI is green; Emulator starts.

---

### MVP — Sprint 2: Core Catalog (2 weeks)

- `TeaBag` model (freezed, `fromJson`/`toJson`)
- `TeaBagService`: Firestore CRUD, `searchTokens` generation
- `StorageService`: `flutter_image_compress` → Firebase Storage upload → `imageUrl`
- `CollectionScreen`: `GridView.builder` (2 columns), sort by newest/name/brand/rating
- `TeaBagCard`: thumbnail via `cached_network_image`, rating stars, brand/name labels
- `DetailScreen`: full metadata, fullscreen photo tap
- `AddEditScreen`: single-scroll form; photo picker + gallery; mandatory fields only
- `SearchScreen`: text search bar with debounce, offline results from Firestore cache
- Filter sheet: tea type (chips) + minimum rating
- `scripts/seed.dart`: load `photos/` → Firestore draft records

**Done when**: Admin can add a new tea bag with photo, see it in the grid, search for it,
and edit/delete it.

---

### MVP — Sprint 3: Viewer Role + Deployment (1 week)

- `AuthService`: sign-in, sign-out, role detection (`/admins/{uid}` check)
- Conditional UI: admin sees Edit/Delete; viewer sees "Request trade" button only
- `TradeProposalScreen` (viewer): form → writes to `trade_proposals/{id}` (no admin inbox)
- Export collection: CSV / JSON download (FR-017)
- Public catalogue toggle in Settings (writes `settings/global.publicCatalogueEnabled`)
- Firebase Hosting for web preview (deferred feature, but hosting config can be added now)
- Android release APK build + signing

**Done when**: Viewer can log in and browse read-only; trade proposal is recorded in
Firestore; APK can be installed on a real Android device.

---

### v1 — Sprint 4: AI Autofill + Trade Inbox (2 weeks)

- Cloud Function `llmAutoFill`: `claude-haiku-4-5-20251001`, base64 photo → metadata JSON
- `ANTHROPIC_API_KEY` in Firebase Functions Secrets
- "Fill with AI" button in `AddEditScreen` (step 2); suggestions shown as editable fields
- Manual fallback on timeout (5 s client threshold, 8 s server timeout)
- Trade proposal admin inbox: `ProposalsInboxScreen`, unread counter, status updates
- `onTradeProposal` Cloud Function trigger (Firestore trigger → admin counter update)
- User management screen (admin can set viewer role)

---

### v1.1 — Sprint 5: iOS + Offline Photos + Thumbnail Pipeline

- iOS build (requires macOS + Xcode + Apple Developer account)
- Offline photo queue: Hive box + `OfflineSyncService` + `SyncStatusBadge`
- Cloud Function `generateThumbnail` (Storage trigger → `sharp` → 200×200 `thumbnailUrl`)
- `TeaBagCard` updated to use `thumbnailUrl` when available
- Custom Claims role management (upgrade from `/admins/{uid}` approach)
- Riverpod code-gen (`riverpod_annotation` + `build_runner`)
- `domain/use_cases/` layer extraction
- Full reference data CRUD (brands, tea types, tags as Firestore collections)
- LLM text search (`llmSearch` via `claude-sonnet-4-6`)

---

### v2 — Future

- Web support (Flutter web target)
- Collection recommendations (`llmRecommend` via `claude-sonnet-4-6`)
- Push notifications for trade proposals (Firebase Cloud Messaging)
- Statistics dashboard (collection map, type distribution)
- OCR / computer-vision recognition
- Integration with external tea databases

---

## Complexity Tracking

No constitution violations requiring justification. N1 and N5 deviations are
time-boxed MVP scope reductions, not architectural additions.
