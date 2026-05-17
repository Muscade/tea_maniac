# Cloud Functions Contracts

**Branch**: `001-tea-collection-app` | **Date**: 2026-05-16

---

## MVP (Sprint 3 baseline — no Cloud Functions)

The MVP has **no Cloud Functions**. All Firebase interactions are direct SDK calls from
the Flutter client. Role checking is via the `/admins/{uid}` Firestore collection.

---

## v1 — AI Autofill

Added in Sprint 4. All callable functions use the `firebase_functions` HTTPS Callable
protocol. Requires the caller to be authenticated.

---

### `llmAutoFill` — AI Metadata Extraction

**Model**: `claude-haiku-4-5-20251001`
**Auth**: Admin only (verified by `exists(/admins/$(request.auth.uid))` in Rules, and
additionally in the function body)

#### Request

```jsonc
{
  "photoBase64": "string",   // JPEG/PNG base64, ≤ 1 MB (already compressed by client)
  "locale": "ru | en"        // preferred language for returned text values
}
```

#### Response (success)

```jsonc
{
  "name": "string | null",
  "brand": "string | null",
  "teaType": "string | null",         // one of the app's enum values or null
  "country": "string | null",         // free text in MVP
  "tags": ["string"],                 // lowercase, max 10
  "notes": "string | null",           // suggested description
  "confidence": "high | medium | low"
}
```

#### Error / Timeout

HTTP 408 / functions error `deadline-exceeded`. Client shows full manual-entry form
with a non-blocking toast: "AI analysis timed out — please fill in manually."
Server-side timeout: 8 s. Client-side threshold: 5 s (shows fallback immediately,
continues waiting and applies result if it arrives within 8 s).

---

### `setUserRole` — Admin Role Assignment (v1)

**Auth**: Admin only

#### Request

```jsonc
{
  "targetUid": "string",
  "role": "admin | viewer"
}
```

#### Response

```jsonc
{ "success": true }
```

In MVP: writes to `/admins/{targetUid}` (creates or deletes the document based on role).
In v1.1: also sets Firebase Custom Claim `role` via Admin SDK.

---

## v1.1 — Full LLM Suite + Thumbnail

### `llmSearch` — Natural-Language Semantic Search

**Model**: `claude-sonnet-4-6`
**Auth**: Admin or Viewer

#### Request

```jsonc
{
  "query": "string",            // max 500 chars
  "collectionSummary": [
    { "id": "string", "name": "string", "brand": "string",
      "teaType": "string", "tags": ["string"] }
  ],
  "locale": "ru | en"
}
```

#### Response

```jsonc
{
  "results": [
    { "id": "string", "relevanceScore": "number", "explanation": "string" }
  ],
  "searchExplanation": "string"  // overall summary
}
```

Max 20 results, ordered by `relevanceScore` descending. Server timeout: 15 s.

---

### `llmRecommend` — Collection Insights

**Model**: `claude-sonnet-4-6`
**Auth**: Admin only
**Rate limit**: 1-hour per-admin TTL (enforced client-side via Hive cache; server
returns HTTP 429 if called more frequently)

#### Request

```jsonc
{
  "collectionSummary": [
    { "id": "string", "name": "string", "brand": "string",
      "teaType": "string", "tags": ["string"], "quantity": "number" }
  ],
  "locale": "ru | en"
}
```

#### Response

```jsonc
{
  "gaps": ["string"],
  "tradeCandidates": [{ "id": "string", "name": "string", "quantity": "number" }],
  "brandsToExplore": ["string"],
  "narrative": "string"
}
```

---

### `generateThumbnail` — Storage Trigger

**Trigger**: `onObjectFinalized` for `tea_bags/{id}/main.jpg`
**Auth**: Internal

1. Read uploaded image from Storage.
2. Resize to 200×200 JPEG (cover crop) with `sharp`.
3. Write to `tea_bags/{id}/thumbnail.jpg`.
4. Update Firestore `tea_bags/{id}` with `thumbnailUrl`.

---

### `onTradeProposal` — Firestore Trigger (v1)

**Trigger**: `onCreate` for `/trade_proposals/{id}`
**Auth**: Internal

Increments admin's unread proposal counter in `/users/{adminUid}`.
In v2: sends push notification via Firebase Cloud Messaging.
