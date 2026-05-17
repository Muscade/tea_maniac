# Firestore Security Rules Contract

**Branch**: `001-tea-collection-app` | **Date**: 2026-05-16

Full rules source lives at `firestore.rules` in the repository root.

---

## MVP Rules (Sprint 3)

### Helper Functions

```javascript
// Admin: document exists in /admins collection
function isAdmin() {
  return request.auth != null &&
    exists(/databases/$(database)/documents/admins/$(request.auth.uid));
}

// Viewer: authenticated non-admin (or admin — admins can also view)
function isViewer() {
  return request.auth != null;
}

function isPublicCatalogueEnabled() {
  return get(/databases/$(database)/documents/settings/global)
    .data.publicCatalogueEnabled == true;
}
```

### Collection Rules

#### `/tea_bags/{id}`

| Operation | Allowed when |
|-----------|-------------|
| read (all fields) | `isViewer()` |
| read (catalogue fields) | `request.auth == null && isPublicCatalogueEnabled()` |
| create | `isAdmin()` |
| update | `isAdmin()` |
| delete | `isAdmin()` |

**Anonymous field restriction** (public catalogue enabled):
Readable fields: `imageUrl`, `name`, `brand`, `teaType`, `country`, `tags`.
Hidden fields: `ratings`, `notes`, `acquisition`, `createdBy`, `searchTokens`.

#### `/admins/{uid}`

| Operation | Allowed when |
|-----------|-------------|
| read | `isAdmin()` |
| write | Firebase Console / Admin SDK only (no client write) |

#### `/users/{uid}`

| Operation | Allowed when |
|-----------|-------------|
| read | `request.auth.uid == uid` or `isAdmin()` |
| create | `request.auth.uid == uid` (on sign-in) |
| update (own doc) | `request.auth.uid == uid` AND not changing `role` field |
| update (any doc) | `isAdmin()` |
| delete | `isAdmin()` |

#### `/trade_proposals/{id}`

| Operation | Allowed when |
|-----------|-------------|
| read | `isAdmin()` or `request.auth.uid == resource.data.fromUserId` |
| create | `isViewer()` AND `request.auth != null` |
| update | `isAdmin()` |
| delete | `isAdmin()` |

#### `/settings/{docId}`

| Operation | Allowed when |
|-----------|-------------|
| read | `isViewer()` or `request.auth == null` |
| write | `isAdmin()` |

---

## v1.1 Rules Update — Custom Claims

When Custom Claims are introduced in v1.1, `isAdmin()` is updated to:

```javascript
function isAdmin() {
  return request.auth != null && request.auth.token.role == 'admin';
}
```

The `/admins` collection check is removed from Rules but the collection is retained
as an audit trail.

---

## Testing Matrix

All rules MUST be covered by `@firebase/rules-unit-testing` tests run against the
Firebase Emulator. Test file: `firestore-rules-tests/rules.test.js`.

| Scenario | Expected |
|----------|---------|
| Admin reads any tea bag | ✅ Allow |
| Admin creates/updates/deletes tea bag | ✅ Allow |
| Viewer reads tea bag | ✅ Allow |
| Viewer creates tea bag | ❌ Deny |
| Viewer updates tea bag | ❌ Deny |
| Anonymous reads tea bag (public catalogue off) | ❌ Deny |
| Anonymous reads tea bag (public catalogue on) | ✅ Allow (catalogue fields only) |
| Anonymous reads `ratings` field (public on) | ❌ Deny |
| Anonymous reads `notes` field (public on) | ❌ Deny |
| Viewer creates trade proposal | ✅ Allow |
| Viewer updates trade proposal status | ❌ Deny |
| Admin reads /admins document | ✅ Allow |
| Viewer reads /admins document | ❌ Deny |
| Client writes /admins document | ❌ Deny |
| User updates own `role` field in /users | ❌ Deny |
| Admin updates role field in any /users doc | ✅ Allow |
| Unauthenticated reads /settings/global | ✅ Allow (needed for isPublicCatalogueEnabled) |
