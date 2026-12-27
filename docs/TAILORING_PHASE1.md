# Phase 1 — Kandoora visual measurement workspace

Open Contacts → Customers → Measurements. The selected customer and selected tenant are reused; no duplicate customer master is created. The workspace opens a dedicated desktop view with editable fields over original front/back garment diagrams. Tab/Enter advances to the next measurement, F10 saves, Escape closes with confirmation if the draft is dirty. All circumference values are full garment circumferences, not flat widths.

## First development slice
- Finished garment Kandoora measurement template: length, neck, chest, waist, hip, sleeve, cuff, hem, shoulder, armhole and optional back length.
- Select enabled and required fields per organization using the template settings.
- Accept decimal and common fraction input; normalize to integer micrometres, display inches or centimetres.
- Preserve immutable measurement revisions and allow reuse of earlier revisions as new drafts.
- Four optional, visually illustrated style groups: neck (round slit, round buttons, stand collar), sleeve (plain, button cuff, open), pocket (side, chest, both, none) and tassel (removable, fixed, none). Menus show a close-up illustration and update the main garment schematic. Unspecified is distinct from an explicit 'none' choice.
- Styles are saved as part of each immutable measurement revision. Use previous measurements & styles to reuse a complete revision, or Use previous style to copy just the style preferences without replacing measurements or notes.
- Session-only preview adapter; a new app session loses records. No real customer data should be entered until authenticated persistence is integrated.
- Diagram anchors and field definitions are illustrative. Confirm conventions (especially armhole, hem, back length, full circumference vs flat width) with the shop before production.

## Configurable style catalogues
Style groups and options are now data-driven via `StyleCatalogue` (see `lib/features/tailoring/domain/style_catalogue.dart`). The built-in `kandooraCatalogue` preserves the original stable IDs. The style panel and cubit consume the catalogue; unknown group/option IDs are rejected. Catalogue version can be persisted with revisions in a later step. Existing diagram drawing continues to recognise the original option IDs and falls back for new ones.

## Database integration contract (not a migration)
TailoringRepository is the boundary for later authenticated API integration. Persist template identity/version, stable field IDs, full-circumference/length kind, required/enabled flags, tenant/customer identity, measurement basis, exact micrometre values, notes and immutable revision ID/timestamp. Server must verify tenant membership/customer relationship, validate active template version and values, enforce idempotency and not accept arbitrary tenant IDs from an untrusted client. Keep prior revisions immutable. Never silently interpret finished garment values as body measurements.
Store style group/option IDs as part of each historical revision, not as mutable references to the latest style selection. `KandooraStyle.toValues/fromValues` is the bounded contract for stable IDs. Missing selections are unspecified; an explicit 'none' is a distinct value. Reject unsupported or cross-group options rather than guessing. The preliminary catalogue and exact illustrations require shop-specific validation.

No server files, migration IDs, financial or stock posting were changed. A MySQL-backed repository requires coordination with the parallel database integration branch.

## Pending Phase 1
- Confirm actual measurement conventions and finalize approved garment illustration with tailor.
- Persist measurement profiles and templates through authenticated API (MySQL/MariaDB).
- Add stitching service/price setup, additional template types and full localization.
- Run Windows acceptance including keyboard navigation and DPI scaling after CI passes.
- Persist catalogue version alongside revisions and allow tenant-level catalogue overrides.
