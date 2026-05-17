# Feature Specification: Tea Bag Collection Manager

**Feature Branch**: `001-tea-collection-app`

**Created**: 2026-05-16

**Status**: Draft

**Input**: User description: "Создай приложение для Android/iOS/Web для просмотра и управления коллекцией чайных пакетиков"

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Browse Collection (Priority: P1)

A collector opens the application and sees their entire tea bag collection presented as a visual
photo grid. They can sort the results and apply filters (by type and rating). List view and grouped
views (by brand, tea type) are planned for v1.1. All previously loaded data is available
without an internet connection.

**Why this priority**: Browsing is the primary daily use-case; without it the app has no value.

**Independent Test**: Launch the app with a pre-loaded collection of 200+ items. Verify that the
grid displays correctly, filtering and sorting work, and the collection count appears in the header.

**Acceptance Scenarios**:

1. **Given** a loaded collection, **When** the user opens the app, **Then** they see a photo-centric
   card grid sorted by newest first.
2. **Given** the grid view, **When** the user selects a different sort order, **Then** items
   re-organise without reloading data from the server.
3. **Given** no internet connection, **When** the user opens the app, **Then** the last
   synchronised collection is displayed from local cache.
4. **Given** the filter panel, **When** the user selects tea type "Green" and minimum rating ★★★,
   **Then** only matching cards are shown and the counter updates.

---

### User Story 2 — Add Tea Bag (Quick Capture Flow) (Priority: P2)

An administrator photographs a new tea bag, confirms or adjusts the AI-suggested metadata
(brand, tea name, type, country, tags), fills in optional details (quantity, acquisition source,
ratings), and saves the entry. The whole flow takes no more than 4 taps from the home screen.

**Why this priority**: Fast capture is the core value proposition for the owner; friction here
means bags go undocumented.

**Independent Test**: From the home screen, add a new tea bag using the camera, accept AI
suggestions, skip optional steps, and confirm the new entry appears in the collection grid.

**Acceptance Scenarios**:

1. **Given** the home screen, **When** the admin taps "Add", **Then** the camera opens immediately.
2. **Given** a captured photo, **When** the AI analysis completes (≤ 5 s), **Then** brand, name,
   type, and country fields are pre-populated as editable suggestions.
3. **Given** AI suggestions, **When** the admin taps "Save" without editing, **Then** the entry is
   created with the suggested values and the admin returns to the collection grid.
4. **Given** an offline state, **When** the admin attempts AI autofill, **Then** a clear message
   explains that AI analysis requires connectivity, and manual entry is offered.
5. **Given** an offline state, **When** the admin completes the add form and taps "Save", **Then**
   the Save button is disabled and an inline message explains that saving a new entry requires
   connectivity. The admin can fill fields offline but must wait for connectivity to save.

---

### User Story 3 — Edit, Delete & Reference Data Management (Priority: P3)

An administrator edits an existing tea bag entry (updating any field, replacing the photo), and
deletes entries with a confirmation step. They also manage shared reference data: brands, tea
types, tags, and countries.

**Why this priority**: Data accuracy depends on reliable edit and reference-management capabilities.

**Independent Test (MVP)**: Open an existing entry, change the brand and photo, save, and
verify changes persist. Then delete the entry with confirmation and verify it is removed.
Add a new inline tag in the edit form and verify it appears on the detail screen.

**Acceptance Scenarios**:

1. **Given** an existing entry, **When** the admin opens it and taps "Edit", **Then** all fields
   are pre-populated and editable.
2. **Given** an edit in progress, **When** the admin replaces the photo and saves, **Then** the new
   photo is shown in the grid and the old one is removed.
3. **Given** an existing entry, **When** the admin taps "Delete" and confirms, **Then** the entry
   disappears from the collection.
4. *(v1 — not in MVP)* **Given** the reference panel, **When** the admin adds a new brand
   "Oolong Masters", **Then** it appears in the brand autocomplete on the add/edit form.
5. *(v1 — not in MVP)* **Given** a brand used by existing entries, **When** the admin tries
   to delete it, **Then** a warning is shown listing how many entries use it.

---

### User Story 4 — LLM Search & Collection Insights (Priority: P4)

A user types a natural-language query (e.g., "show me caffeine-free teas from Asia") and receives
a ranked list of matching tea bags with a short explanation. On the Recommendations tab, the system
analyses the whole collection and suggests what is missing, what could be offered for trade
(many duplicates), and interesting brands to explore.

**Why this priority**: Intelligent search differentiates the app from a simple photo album and
increases long-term engagement.

**Independent Test**: Enter the query "evening herbal teas without caffeine". Verify the results
list relevant entries and includes a one-sentence explanation. Open the Recommendations tab and
verify a non-empty list of suggestions is returned.

**Acceptance Scenarios**:

1. **Given** a natural-language query, **When** results arrive (≤ 10 s), **Then** the list is
   ordered by relevance and each result shows why it was matched.
2. **Given** no internet connection, **When** the user opens LLM search, **Then** an information
   banner explains the feature requires connectivity and text search falls back to offline mode.
3. **Given** the Recommendations tab, **When** the user taps "Refresh", **Then** a fresh analysis
   is returned (no more frequently than once per hour, based on elapsed time only — collection
   changes do not reset the timer).
4. **Given** the text search bar, **When** the user types a partial brand or tag name, **Then**
   matching entries appear within 300 ms using local data (offline-capable).

---

### User Story 5 — Viewer Role & Trade Proposals (Priority: P5)

A registered viewer browses the collection (read-only), selects a tea bag they want, and sends
a trade or acquisition proposal with an optional message. The administrator sees a counter of
unread proposals and can accept, decline, or counter-offer each one.

**Why this priority**: Sharing and exchange are the social layer that gives the collection a
purpose beyond personal cataloguing.

**Independent Test**: Log in as a viewer, open any tea bag detail page, submit a trade proposal
with a message, then switch to the admin account and verify the proposal appears in the inbox
with the correct status "Pending".

**Acceptance Scenarios**:

1. **Given** a viewer is logged in, **When** they open a tea bag detail page, **Then** they see
   "Request trade" / "I want this" but no Edit or Delete buttons.
2. **Given** a submitted proposal, **When** the admin opens the Proposals section, **Then** they
   see sender name, target item, message, and date.
3. **Given** a proposal, **When** the admin replies and changes status to "Accepted", **Then**
   the viewer can see the updated status in their sent proposals list.
4. **Given** an anonymous visitor (not logged in), **When** they attempt to submit a proposal,
   **Then** they are prompted to log in first.

---

### Edge Cases

- What happens when the photo exceeds the maximum allowed size? → The system MUST automatically
  compress it; if compression still exceeds limits, the user sees an actionable error.
- How does the system handle a duplicate brand name when adding via autocomplete? → Case-insensitive
  match prevents creation of duplicate brand entries.
- What if the AI autofill times out? → The form remains open and fully editable; a non-blocking
  toast notifies the user that AI analysis timed out.
- What if a viewer is revoked access by the admin? → Active sessions are invalidated and the
  user is redirected to the login screen on next action.
- What if the admin attempts to save a new entry while offline? → The Save button is disabled and
  an inline message explains that creating new entries and uploading photos require connectivity.
  Existing entries remain browsable from the Firestore offline cache.

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The system MUST support three access levels: Administrator (full CRUD), Viewer
  (read + propose trade), and Anonymous (read-only public catalogue if enabled by admin).
- **FR-002**: The collection view MUST offer a photo grid display mode in MVP. List view and
  grouped views (by brand, by tea type) are planned for v1.1.
- **FR-003**: Display mode preference and sort order MUST persist across sessions per device.
- **FR-004**: Each tea bag entry MUST store: photo, brand, tea name, tea type, variety/series,
  manufacturer, country of origin, quantity, acquisition source, acquisition date, acquisition
  location, packaging rating (1–5), taste rating (1–5, with "not tasted" flag), tags, and
  free-text comment.
- **FR-005**: The add-item flow MUST be completable in ≤ 4 steps; only photo + brand + name
  are mandatory — all other fields are optional and skippable.
- **FR-006** *(v1.1 — not in MVP)*: When adding or editing an item, the system MUST offer
  AI-assisted metadata suggestions (brand, name, type, country, tags) based on the uploaded
  photo. In MVP, the AI autofill button is present as a placeholder; the feature is implemented
  in v1.1 via a Cloud Function.
- **FR-007** *(v1.1 — not in MVP)*: AI suggestions MUST be presented as individual editable
  fields; none are applied automatically without user action.
- **FR-008**: The system MUST support text search across brand, name, variety, tags, and
  comments using offline-capable local indexing.
- **FR-009** *(v1.1 — not in MVP)*: The system MUST support natural-language (LLM) search that
  returns a ranked list with a per-result explanation.
- **FR-010** *(v1.1 — not in MVP)*: The system MUST provide a Collection Insights /
  Recommendations view that analyses the full collection and surfaces gaps, trade candidates,
  and brands to explore.
- **FR-011** *(v1 — not in MVP)*: Administrators MUST be able to manage reference data: brands,
  tea types, tags, and countries. In MVP, brands and countries are free-text fields; tags are
  managed inline during add/edit.
- **FR-012** *(v1 — not in MVP)*: Deletion of a reference item used by existing entries MUST
  require confirmation and inform the admin how many entries are affected.
- **FR-013**: Viewers MUST be able to submit trade or acquisition proposals for specific items,
  optionally including a free-text message.
- **FR-014** *(v1 — not in MVP)*: Administrators MUST see an unread-proposal counter and be able
  to set the status of each proposal (Pending → Accepted / Declined / Counter-offered) and reply
  with a message. In MVP, proposals are stored in Firestore and viewable by admin in a read-only
  list.
- **FR-015**: The system MUST support interface language switching between Russian and English
  without requiring an app restart.
- **FR-016**: The system MUST support light, dark, and system-default themes.
- **FR-017**: Administrators MUST be able to export the collection as CSV or JSON.
- **FR-018**: Administrators MUST be able to configure whether anonymous users can view the
  public catalogue.
- **FR-019**: Administrators MAY edit text fields of existing tea bag entries while offline via
  Firestore offline persistence. Creating new entries and uploading photos require connectivity;
  when offline, the Save button for new entries is disabled with an explanatory message. Full
  offline create with local draft queue is planned for v1.1.
- **FR-020**: When the public catalogue is enabled, anonymous users MUST see only catalogue
  fields: photo, brand, tea name, tea type, country of origin, and tags. Ratings, free-text
  comments, and acquisition details (source, date, location) MUST NOT be visible to anonymous
  users.
- **FR-021** *(v1.1 — not in MVP)*: The system MUST display a persistent sync-status indicator
  for any entries or edits pending upload. On sync completion, the indicator MUST be cleared
  automatically.

### Key Entities

- **TeaBag**: The core collection item. Has a photo, descriptive metadata, acquisition history,
  ratings, tags, and a quantity counter.
- **Brand**: Reference entity. Name, country, website, logo, notes.
- **TeaType**: Reference entity. Localised name (ru/en), icon, display order, colour.
- **Tag**: Reference entity. Label and display colour.
- **User**: Has a role (admin / viewer). Owns a wishlist and a list of submitted proposals.
- **TradeProposal**: Links a Viewer to a specific TeaBag. Contains a message, status, and
  admin reply.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A user can browse the full collection of 200+ items without perceivable lag or
  dropped animation frames in any display mode.
- **SC-002**: Adding a new tea bag — from opening the camera to seeing the entry in the grid —
  takes no more than 4 interaction steps.
- **SC-003** *(v1.1 — not in MVP)*: AI metadata suggestions are returned within 5 seconds of
  photo upload under normal connectivity; a manual-entry fallback is offered on timeout.
- **SC-004** *(v1.1 — not in MVP)*: Natural-language search results are returned within
  10 seconds; each result includes a plain-language explanation of why it was matched.
- **SC-005**: Text search returns results within 300 ms and works without an internet connection.
- **SC-006**: The app supports browsing and text search without an internet connection via
  Firestore offline cache. Creating new entries and uploading photos require connectivity; an
  explanatory message is shown when offline. Full offline create/edit is planned for v1.1.
- **SC-007**: A viewer's trade proposal is stored in Firestore and visible to the
  administrator in a read-only proposals list (MVP). Admin reply and status transitions
  (Accepted / Declined / Counter-offered) are v1 features (FR-014).
- **SC-008**: The interface is fully functional in both Russian and English; all labels, error
  messages, and notifications switch language without restarting the app.

---

## Clarifications

### Session 2026-05-16

- Q: When the public catalogue is enabled, what collection data can anonymous users see? →
  A: Anonymous users see catalogue fields only (photo, brand, name, type, country, tags);
  ratings, comments, and acquisition details are hidden.
- Q: Can new entries be created or edited while the device is offline? →
  A: Text edits to existing entries work offline via Firestore cache. Creating new entries and
  uploading photos require connectivity in MVP; full offline create with draft queue is planned
  for v1.1.
- Q: Should the 1-hour recommendation cache be invalidated when items are added or edited? →
  A: No — time-based TTL only; collection changes do not reset the 1-hour timer.

---

## Assumptions

- The primary user (Administrator) is a single person who is also the app owner; multi-admin
  support is out of scope for v1.
- The initial collection (47 tea bags from the `photos/` directory) will be seeded into the
  system via a one-time administrative script before public launch.
- Public anonymous browsing is opt-in and disabled by default; the admin enables it manually.
- Push notifications for incoming trade proposals are out of scope for v1 (in-app counter is
  sufficient).
- OCR / computer-vision recognition of tea bag text from photos is out of scope for v1;
  AI metadata suggestions are based on photo content analysis, not character recognition.
- History of changes to individual tea bag entries is not required for v1.
- The trade/exchange feature does not include an automated marketplace; all negotiation
  happens through the message exchange between viewer and admin.
- Invitation of new viewers is handled manually by sharing a sign-up link; automated
  email invitations are out of scope for v1.
