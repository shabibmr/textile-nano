# Phase 1 — Kandoora visual measurement workspace

Open Contacts → Customers → Measurements. The selected customer and selected tenant are reused; no duplicate customer master is created. The workspace opens a dedicated desktop view with editable fields over original front/back garment diagrams. Tab/Enter advances to the next measurement, F10 saves, Escape closes with confirmation if the draft is dirty. All circumference values are full garment circumferences, not flat widths.

## First development slice
- Finished garment Kandoora measurement template: length, neck, chest, waist, hip, sleeve, cuff, hem, shoulder, armhole and optional back length.
- Select enabled and required fields per organization using the template settings.
- Accept decimal and common fraction input; normalize to integer micrometres, display inches or centimetres.
- Preserve immutable measurement revisions and allow reuse of earlier revisions as new drafts.
- Four optional, visually illustrated style groups: neck (round slit, round buttons, stand collar), sleeve (plain, button cuff, open), pocket (side, chest, both, none) and tassel (removable, fixed, none). Menus show a close-up illustration and update the main garment schematic. Unspecified is distinct from an explicit 'none' choice.
- Styles are saved as part of each immutable measurement revision. Use previous measurements & styles to reuse a complete revision, or Use previous style to copy just the style preferences without replacing measurements or notes.
- Saved measurements are stored on the server per customer. Run `node scripts/migrate-customer-measurements.js` in `server/` before using them. Field settings (enabled/required) still reset when the app restarts.
- A tailor work order created from saved measurements also returns their date, styles, stitching choices and notes (`measurement_source`).
- A tailor work order created without measurements copies the customer's latest ones, matching each item measurement point to a field label by name (ignoring case), in inches.
- Saving a contact creates its party ledger (Sundry Debtors, or Sundry Creditors for a vendor). Run `node scripts/backfill-party-ledgers.js` in `server/` once for contacts saved earlier.
- A tailor work order can be given `customer_measurement_id` (the saved record's id) with typed lengths, so its styles, stitching choices and notes stay with the order.
- The Work orders tab lists, creates, edits and moves tailor work orders, and records advances and tailor payments.
- Diagram anchors and field definitions are illustrative. Confirm conventions (especially armhole, hem, back length, full circumference vs flat width) with the shop before production.

## Style catalogue
`StyleCatalogue` (see `lib/features/tailoring/domain/style_catalogue.dart`) lists the style groups and options that the panel shows. Custom options are not supported yet: the cubit and the drawings still use the fixed `KandooraStyleGroup` / `KandooraStyleOption` enums, so an option added only to the catalogue is ignored when picked. The built-in `kandooraCatalogue` matches those enum IDs.

## Server storage
`ApiTailoringRepository` calls `GET` and `POST /api/contacts/:id/measurements`. Saved records are never edited. Measurements are not separated by organization, the same as contacts on this server. Never silently interpret finished garment values as body measurements.
Store style group/option IDs as part of each historical revision, not as mutable references to the latest style selection. `KandooraStyle.toValues/fromValues` is the bounded contract for stable IDs. Missing selections are unspecified; an explicit 'none' is a distinct value. Reject unsupported or cross-group options rather than guessing. The preliminary catalogue and exact illustrations require shop-specific validation.


## Pending Phase 1
- Confirm actual measurement conventions and finalize approved garment illustration with tailor.
- Persist measurement field settings (templates) on the server.
- Add stitching service/price setup, additional template types and full localization.
- Run Windows acceptance including keyboard navigation and DPI scaling after CI passes.
- Persist catalogue version alongside revisions and allow tenant-level catalogue overrides.
