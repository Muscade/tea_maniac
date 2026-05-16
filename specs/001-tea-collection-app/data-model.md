# Data Model: Tea Bag Collection Manager

**Branch**: `001-tea-collection-app` | **Date**: 2026-05-16
**MVP scope**: Android only. Simplified flat model — normalized reference collections
deferred to v1.1.

---

## MVP Firestore Collections

### `/tea_bags/{teaBagId}`

One document per tea bag. Brand, country, and tea type are stored as free-text / enum
strings in MVP (no foreign keys to reference collections).

```jsonc
{
  // Identity
  "id": "string",             // Firestore auto-id
  "name": "string",           // tea name, e.g. "Natural Rooibos" — REQUIRED

  // Classification (free-text in MVP; normalized refs added in v1.1)
  "brand": "string",          // e.g. "Dilmah" — REQUIRED, case-preserved
  "teaType": "string",        // enum: black|green|white|oolong|pu_erh|herbal|fruit|rooibos|other
  "variety": "string | null", // series/grade, e.g. "FTGFOP1"
  "country": "string | null", // free text in MVP, e.g. "Sri Lanka"

  // Media (single image in MVP; thumbnailUrl added in v1.1)
  "imageUrl": "string | null",  // Firebase Storage compressed download URL

  // Quantity
  "quantity": "number",         // integer ≥ 0; default 1

  // Acquisition
  "acquisition": {
    "source": "string | null",  // "gift", "bought in Vienna", "trade"
    "date": "Timestamp | null"
  },

  // Ratings
  "ratings": {
    "packaging": "number | null",  // 1–5 stars or null
    "taste":     "number | null",  // 1–5 stars or null
    "tasted":    "boolean"         // false by default
  },

  // Discovery
  "tags":     ["string"],      // lowercase free-text tags, e.g. ["oolong","taiwan"]
  "notes":    "string | null", // admin free-text comment

  // Search index (regenerated on every save — offline text search)
  "searchTokens": ["string"],  // lowercase tokens: brand + name + variety + tags + country

  // Audit
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp",
  "createdBy": "string"        // Firebase Auth UID
}
```

**Validation rules**:
- `name` and `brand` MUST NOT be empty.
- `teaType` MUST be one of the defined enum values; defaults to `"other"`.
- `quantity` MUST be a non-negative integer.
- `ratings.packaging` and `ratings.taste` MUST be in [1, 5] or null.

**Anonymous visibility** (when public catalogue is enabled):
Fields exposed to unauthenticated readers: `imageUrl`, `name`, `brand`, `teaType`,
`country`, `tags`. Fields `ratings`, `notes`, `acquisition`, `createdBy` are restricted
via Firestore Security Rules.

**Firestore indexes** (MVP):
- `(createdAt DESC)` — default sort, newest first
- `(brand ASC, name ASC)` — sort by brand
- `(ratings.packaging DESC, createdAt DESC)` — sort by rating
- `array-contains: searchTokens` — offline text search

---

### `/admins/{uid}`

Singleton-per-admin collection used by Security Rules to identify admin users.
Replaces Custom Claims for MVP; admin sets this via Firebase Console or seed script.

```jsonc
{
  "uid":       "string",    // matches Firebase Auth UID
  "email":     "string",
  "createdAt": "Timestamp"
}
```

**Role invariant**: Security Rules check `exists(/databases/$(database)/documents/admins/$(request.auth.uid))`.
No field read required — existence check only.

**Upgrade path (v1.1)**: Replaced by Firebase Custom Claims (`request.auth.token.role`).
The collection is kept for backward compatibility during the transition.

---

### `/users/{uid}`

One document per registered user, created on first sign-in.

```jsonc
{
  "uid":         "string",
  "email":       "string",
  "displayName": "string",
  "role":        "admin | viewer",  // for fast UI rendering; Rules use /admins check
  "isActive":    "boolean",
  "createdAt":   "Timestamp",
  "lastSeenAt":  "Timestamp"
}
```

---

### `/trade_proposals/{proposalId}`

MVP: viewer submits a proposal; it is stored and admin can view it via Firestore Console
or a basic list in v1 (full admin inbox UI deferred to v1).

```jsonc
{
  "id":                "string",
  "fromUserId":        "string",  // viewer UID
  "fromUserName":      "string",  // display name snapshot
  "targetTeaBagId":    "string",
  "targetTeaBagName":  "string",  // tea bag name snapshot
  "message":           "string | null",
  "status":            "pending",  // only state in MVP
  "createdAt":         "Timestamp"
}
```

**v1 additions**: `adminReply`, `status` transitions (accepted/declined/counter_offered),
`readByAdmin` flag, `onTradeProposal` Cloud Function trigger.

---

### `/settings/global`

Singleton document for app-wide configuration.

```jsonc
{
  "publicCatalogueEnabled": "boolean"  // default: false
}
```

---

## Firebase Storage Layout (MVP)

```
gs://<project>.firebasestorage.app/
└── tea_bags/
    └── {teaBagId}/
        └── main.jpg      // compressed by client (≤ 500 KB)
```

No `thumbnail.jpg` in MVP. `TeaBagCard` uses `cached_network_image` with a placeholder
shimmer until `main.jpg` loads.

**v1.1 addition**: `generateThumbnail` Cloud Function creates `thumbnail.jpg` (200×200)
on Storage upload. `TeaBagCard` switches to `thumbnailUrl` when available.

---

## searchTokens Generation

Generated by `_buildSearchTokens(TeaBag bag)` in `TeaBagService`:

```dart
// Pseudo-code
final tokens = <String>{};
tokens.addAll(_tokenize(bag.brand));
tokens.addAll(_tokenize(bag.name));
if (bag.variety != null) tokens.addAll(_tokenize(bag.variety!));
if (bag.country != null) tokens.addAll(_tokenize(bag.country!));
tokens.addAll(bag.tags.map((t) => t.toLowerCase()));
return tokens.toList();

String _tokenize(String s) => s.toLowerCase().split(RegExp(r'\s+')).where((t) => t.length > 1);
```

Stored as an array; queried with `where('searchTokens', arrayContains: queryToken)`.
Multi-token queries split the query string and intersect results client-side (acceptable
for ≤ 500 items).

---

## Post-MVP Data Model Changes

### v1.1 — Normalized Reference Collections

```text
/brands/{brandId}      — name, country, website, logoUrl, notes
/tea_types/{typeId}    — nameRu, nameEn, icon, sortOrder, colorHex
/tags/{tagId}          — name, colorHex
```

Migration: `TeaBagService` updated to write `brandId`, `teaTypeId` in addition to (or
instead of) free-text fields. A one-time migration script normalizes existing documents.

### v1.1 — Offline Photo Queue (Hive)

```
Box: offlinePhotoQueue
  Key:   {teaBagId}
  Value: localFilePath (String)

Box: settings
  Key:   viewMode, sortBy, locale, theme, lastSyncAt
```

`OfflineSyncService` drains the queue on connectivity restore, uploads photos, and
updates `imageUrl` + `thumbnailUrl` in Firestore.
