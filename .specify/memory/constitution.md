<!--
SYNC IMPACT REPORT
==================
Version change: 1.0.0 → 1.1.0
Principles modified: none (unchanged)
Sections modified:
  - Development Workflow: added mandatory per-task git commit rule (gate V)
Sections added: none
Sections removed: none
Templates reviewed:
  - .specify/templates/plan-template.md ✅ Constitution Check section compatible — no change required
  - .specify/templates/spec-template.md ✅ No new mandatory sections required — no change required
  - .specify/templates/tasks-template.md ✅ Notes section updated: "Commit after each task or logical group"
    → "MUST commit after each task before moving to the next"
  - .specify/templates/commands/ ✅ No command files found (skip)
Deferred TODOs: none — all placeholders resolved.
-->

# Tea Collection App Constitution

## Core Principles

### I. Code Quality

All Dart/Flutter source code MUST pass `flutter analyze` with zero errors and zero warnings
before any PR is merged. Code MUST follow clean architecture separation: `domain/` entities
and use-cases MUST NOT import from `data/` or `features/`. Every public API in `data/` and
`domain/` layers MUST carry explicit type annotations; use of `dynamic` requires an inline
comment explaining why it cannot be avoided. Firestore Cloud Function code (TypeScript) MUST
compile without errors and MUST pass `eslint` with the project-level config.

**Rationale**: The single-owner nature of this project means code smell accumulates silently.
Static analysis and architecture discipline prevent technical debt from compounding across
the Flutter + Firebase + Cloud Functions stack.

### II. Testing Standards

Domain use-cases MUST have unit-test coverage ≥ 80 % (measured by `flutter test --coverage`).
Firestore Security Rules MUST be covered by `@firebase/rules-unit-testing` tests that verify
all three role combinations: admin, viewer, and anonymous. New Cloud Functions MUST include at
least one integration test executed against the Firebase Emulator Suite. Widget tests MUST
exist for `CollectionScreen` and `AddEditItemScreen`. Tests are written before implementation
(red → green → refactor); no feature branch may be merged with failing tests in CI.

**Rationale**: Derived from the project Quality Gates (docs/01-constitution.md §5). Security
rule regressions are invisible without automated coverage. Domain coverage ≥ 80 % provides
confidence without over-engineering the test suite.

### III. User Experience Consistency

The application MUST be mobile-first: all primary workflows are designed for one-handed phone
use before tablet or web adaptation. Adding a new tea bag MUST be completable in ≤ 4 taps
from the home screen. The visual catalog (photo-centric card grid) is the canonical
presentation mode; list and grouped views MUST NOT sacrifice photo prominence. All UI text
MUST exist in both Russian (primary) and English; language switching MUST take effect without
an app restart. LLM suggestions (autofill, semantic search, recommendations) MUST be
presented as editable proposals and MUST NOT be auto-applied without explicit user
confirmation.

**Rationale**: Derived from Design Principles (docs/01-constitution.md §4). The primary user
is a collector adding bags immediately after receipt, often one-handed. Consistent visual
language and full localization serve both the administrator and international viewers.

### IV. Performance Requirements

Scrolling through 200+ tea bag cards MUST maintain 60 fps on a mid-range Android device,
verified via Flutter DevTools performance overlay before any release. Photos MUST be
compressed to ≤ 500 KB before upload to Firebase Storage. The `llmAutoFill` Cloud Function
MUST return a result within 5 seconds; on timeout it MUST surface a manual-entry fallback
rather than blocking the form. LLM search (`llmSearch`) MUST return results within 10
seconds. Text search via Firestore `searchTokens` MUST operate offline using Firestore's
local persistence cache.

**Rationale**: Derived from Acceptance Criteria across F-01, F-03, F-06
(docs/03-features.md) and the Quality Gates table (docs/01-constitution.md §5).
Scroll-performance regressions are immediately user-visible and erode trust in the
photo-centric catalog that is central to the product experience.

## Non-Negotiable Constraints

These constraints MUST NOT be relaxed without an explicit constitutional amendment:

| # | Constraint |
|---|-----------|
| N1 | The application MUST run on Android, iOS, and web from a single Flutter codebase. |
| N2 | All collection data MUST be stored in Firebase Firestore; no alternative backend is permitted in v1. |
| N3 | Offline viewing of previously loaded collection data MUST work via Firestore's offline persistence cache. |
| N4 | Photos MUST be compressed to ≤ 500 KB before upload to Firebase Storage. |
| N5 | Administrator and Viewer roles MUST be enforced at the Firestore Security Rules level, not only in UI logic. |
| N6 | The Anthropic API key MUST NOT reach the client; all Claude API calls MUST be proxied through Cloud Functions. |
| N7 | All UI text MUST be localized in Russian and English using the `intl` + ARB mechanism; no hardcoded strings. |

## Development Workflow

**Quality gates that MUST pass on every pull request:**

1. `flutter analyze` — zero errors, zero warnings.
2. `flutter test --coverage` — domain layer coverage ≥ 80 %.
3. Firebase Security Rules tests pass (`npm test` in `firestore-rules-tests/`).
4. Manual smoke: add a new tea bag from photo to saved in ≤ 4 taps.
5. For PRs touching list or scroll rendering: Flutter DevTools timeline confirms 60 fps on
   200+ items before merge.

**Per-task commit discipline (gate V):**

Each completed implementation task MUST be committed to git before the next task begins.
The commit message MUST reference the task ID from `tasks.md` (e.g.,
`feat: implement TeaBagService [T020]`). Parallel tasks (marked `[P]`) MAY be batched into
a single commit if they are completed together, but each batch MUST be committed before
moving to any dependent task. This rule creates an atomic, bisectable history tied to the
task plan and makes it trivial to identify which task introduced a regression.

**Amendment procedure**: Any change to a Core Principle or Non-Negotiable Constraint requires
a written rationale documenting why the current rule is insufficient, a version bump per the
versioning policy below, and an update of all affected Specify templates.

**Complexity justification**: Any addition of a new Flutter package, Cloud Function, or
Firestore top-level collection MUST be documented in the relevant `plan.md` under the
"Complexity Tracking" section.

## Governance

This constitution supersedes all ad-hoc development conventions. All feature plans
(`plan.md`) and specifications (`spec.md`) MUST include a "Constitution Check" section
verifying compliance with Core Principles I–IV and all Non-Negotiable Constraints N1–N7.

**Versioning policy**:
- MAJOR: Removal or backward-incompatible redefinition of a Core Principle or Non-Negotiable
  Constraint.
- MINOR: Addition of a new principle, constraint, or section with materially expanded
  guidance.
- PATCH: Clarifications, wording corrections, or typo fixes that do not alter intent.

**Compliance review**: Conducted at each phase boundary (Phase 0→1, 1→2, 2→3, 3→4) as
part of the Definition of Done check defined in `docs/05-roadmap.md`.

**Runtime guidance references**:
- Technology choices: `docs/02-tech-stack.md`
- Feature acceptance criteria: `docs/03-features.md`
- Phase definitions and DoD: `docs/05-roadmap.md`
- Data model and security rules: `docs/04-data-model.md`

**Version**: 1.1.0 | **Ratified**: 2026-05-16 | **Last Amended**: 2026-05-17
