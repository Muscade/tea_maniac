# Research: Tea Bag Collection Manager

**Branch**: `001-tea-collection-app` | **Date**: 2026-05-16
**Note**: Research updated to reflect MVP-first approach. MVP = Android only.

---

## 1. MVP Platform Scope

**Decision**: Android only for MVP. Single Flutter codebase retained so iOS (v1.1) and
Web (v2) are additive build targets, not code changes.

**Rationale**: Camera, `flutter_image_compress`, Firebase Storage upload, and Firestore
offline persistence all behave consistently on Android without platform-specific workarounds.
Web adds meaningful complexity: `image_picker` on Web requires `html` channel instead of
native camera, Storage upload APIs differ, and Firestore offline uses IndexedDB with
multi-tab edge cases. Deferring Web removes an entire matrix of platform bugs from the MVP.

**Alternatives considered**:
- Android + iOS from day one: Adds macOS + Xcode + Apple Developer account requirement
  upfront; deferred to v1.1.
- Android + iOS + Web: Constitutional N1 requirement (fully satisfied at v2);
  too many platform edge cases for a single MVP sprint.

---

## 2. Flat Architecture for MVP

**Decision**: `models/` + `services/` + `features/` + `shared/` — no `domain/` layer.

**Rationale**: For ≤ 500 tea bags and a single developer, the cost of entity/model
mapping, use-case abstractions, Riverpod code-gen, freezed adapters, and repository
interfaces exceeds the benefit until the business logic genuinely accumulates complexity.
Starting flat and extracting a `domain/` layer in v1.1 is less risky than building the
full architecture up front and discovering the abstractions were wrong.

**Alternatives considered**:
- Full Clean Architecture from day one: Higher quality ceiling but slower MVP. Rejected
  in favour of "working catalog first, refactor second."
- BLoC instead of Riverpod: More ceremony; Riverpod plain providers are sufficient
  without code-gen.

---

## 3. Role Enforcement — /admins Collection vs Custom Claims

**Decision (MVP)**: Firestore Security Rules check `exists(/admins/$(request.auth.uid))`.
No Custom Claims in MVP.

**Rationale**: Custom Claims require a Cloud Function to set them, which means deploying
and managing a function before the app has any LLM features. The `/admins/{uid}` collection
approach provides the same security guarantees (role checked server-side in Rules, not
client-only) with zero Cloud Function dependency. The admin UID is set once via Firebase
Console or `scripts/seed.dart`.

**Upgrade path**: In v1.1, when Cloud Functions are deployed for AI autofill, the
`setUserRole` function adds Custom Claims. Security Rules are updated to check
`request.auth.token.role` instead of the collection. The `/admins` collection is kept as
a fallback during transition.

**Alternatives considered**:
- Hardcoded admin UID in Security Rules: Simpler but requires rules deployment to change
  the admin; rejected because the `/admins` collection approach is just as simple and
  doesn't embed a UID in source code.

---

## 4. LLM Model Tiering (v1+)

**Decision**: `claude-haiku-4-5-20251001` for `llmAutoFill` (v1);
`claude-sonnet-4-6` for `llmSearch` and `llmRecommend` (v1.1 / v2).

**Rationale**: Autofill is a structured extraction task (read a label → emit JSON).
Haiku handles this accurately at ~10× lower cost and ~2× faster response than sonnet.
Semantic search and recommendations require nuanced multi-document reasoning over the full
collection — sonnet's stronger comprehension materially improves result quality there.

**Alternatives considered**:
- Sonnet for everything: Simpler prompt engineering but unnecessary cost/latency for autofill.
- No LLM in MVP: Adopted — AI autofill deferred to v1. Text search via `searchTokens` covers
  80–90 % of use-value on a collection of 50–500 items.

---

## 5. Photo Pipeline

**Decision (MVP)**: Single compressed image (`main.jpg`, ≤ 500 KB) stored in Firebase
Storage. `TeaBagCard` loads `imageUrl` via `cached_network_image` with a placeholder.

**Rationale**: The full pipeline (compress → upload → Cloud Function → thumbnail → Firestore
update) has 5 failure points. For MVP, eliminating the thumbnail step reduces the pipeline
to 3 steps (compress → upload → display) and removes a Cloud Function deployment dependency.
The user experience is acceptable: `cached_network_image` lazy-loads and caches on device.

**v1.1 addition**: `generateThumbnail` Cloud Function (Storage trigger → `sharp` → 200×200
`thumbnailUrl`). `TeaBagCard` switches to `thumbnailUrl` when available.

**Alternatives considered**:
- Client-side thumbnail generation (resize before upload): Creates two uploads per add,
  doubling Storage write costs and complexity.
- No image caching: Rejected; `cached_network_image` is a zero-config win.

---

## 6. Offline Strategy

**Decision (MVP)**: Metadata browse + text search offline via Firestore's built-in cache.
Photo upload requires connectivity — if offline, show a non-blocking message and allow
manual field entry but disable the save button when no photo is attached.

**Rationale**: The clarification step chose offline create/edit (Option B), but the MVP
review identified the offline photo queue as the highest-risk component: app backgrounded
before upload, partial upload, merge conflict, platform-specific Storage behavior. Deferring
photo queue to v1.1 removes the riskiest implementation piece while keeping the value
proposition intact — most adds happen at home or at a shop with connectivity.

**v1.1 addition**: Hive-backed `offlinePhotoQueue` + `OfflineSyncService`. Entries created
offline are saved with `syncStatus: "pending_photo"` and displayed immediately; photos
upload on reconnection.

**Alternatives considered**:
- Full offline from MVP: Technically correct but too risky given the photo pipeline
  complexity. Deferred per MVP review.

---

## 7. Text Search (MVP)

**Decision**: Client-side tokenisation into `searchTokens` array in each Firestore document;
queried with `array-contains`. Works offline via Firestore cache.

**Rationale**: For ≤ 500 items, this covers 80–90 % of user value without any external
search service. Multi-word queries split the string and intersect results client-side —
acceptable performance.

**Alternatives considered**:
- Algolia / Typesense: Full-text + fuzzy, but third-party service cost and sync complexity.
  Overkill for a personal collection.
- Prefix search with `orderBy`/`startAt`: Single-field only; doesn't support cross-field
  queries. Rejected.

---

## 8. Recommendation Cache (v1.1+)

**Decision**: 1-hour TTL in Hive. Time-based only — collection changes do not reset timer.

**Rationale**: Adopted per user clarification (Q3 in `/speckit-clarify`). Collection growth
is slow; event-driven invalidation adds complexity without meaningful benefit.

---

## 9. CI/CD

**Decision**: GitHub Actions — `flutter-ci.yml` (lint + test on PR),
`deploy.yml` (Firebase hosting + functions on merge to `main`).

Firebase Emulator: all Security Rules tests and integration tests run against the emulator
(`firebase emulators:start --only firestore,storage,auth`).
