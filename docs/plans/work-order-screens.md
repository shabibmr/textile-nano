# Plan: tailor work order screens

"Work order" here means the **tailor work order** (`/api/tailor-work-orders`, see `GLOSSARY.md`). The factory work order (`/api/work-orders`) is out of scope.

## Where things stand

The server can create, list, read, edit, move status, cancel, take advances and pay the tailor. The Flutter app has no work order screen; it only shows work order reports.

## Gaps to close first (server)

| # | Gap | Change | Needed for |
|---|-----|--------|-----------|
| S1 | A contact created in the app gets no ledger, and the app cannot link one. Create requires both ledgers, so a new customer or tailor cannot be ordered. | Create the party ledger when a contact is saved (Sundry Debtors for a customer, Sundry Creditors for a vendor), and backfill existing contacts. | New order |
| S2 | Sending `measurements` loses the link to the saved record, so its styles, stitching choices and notes do not reach the order. | Accept `customer_measurement_id` together with `measurements` on create, and check it belongs to the customer. | New order, Detail |
| S3 | An order read returns voucher ids only, not each advance or payment. | Add `advances` and `tailor_payments` (voucher number, date, amount, cancelled) to the read. | Detail |

A contact of type `Both` has one party ledger under S1, in the group of its first type.

## Screens

A new **Work orders** tab in `HomeShell`.

### 1. List
- Columns: order number, customer, tailor, finished item, expected delivery, status, customer due, tailor due.
- Filter by status, search by order number or customer. Both run in the app.
- Overdue open orders are marked. Button: **New order**. Row click opens Detail.
- Customer, tailor and item names come from the contacts and items lists; the order read returns ids.

### 2. New order (one scrolling form)
| Section | Fields |
|---|---|
| Parties | Branch, customer, tailor (from `/contacts/vendors`), each party's ledger (filled in when there is only one) |
| Garment | Finished item, expected delivery, customer price, stitching rate |
| Measurements | One input per measurement point of the item, in inches, prefilled from the customer's latest saved measurements by label (ignoring case). Unmatched points are empty and required. |
| Raw materials | Optional rows: item, unit, quantity |

- No quantity field: one order is one garment.
- Say on the Save button area that saving posts the sale and the tailor bill (ADR 0002).
- Show the server's error message as returned (missing voucher config, no active fiscal year, and so on).
- While saving, the button is disabled, so one order cannot post twice.

### 3. Detail
- Header with number, status and both amounts due (negative shown as credit to that party).
- One button for the next status (Start, Complete, Deliver) and **Cancel order** with a confirmation that names the two vouchers it cancels.
- Measurements, raw materials, and the style, stitching and notes from the saved record.
- **Add advance** and **Pay tailor** dialogs: amount, date, voucher number, cash or bank ledger. Both hidden when the order is cancelled.
- History of advances and payments.

### 4. Edit (the New order form, reused)
- Editable until Delivered or Cancelled: parties, prices, measurement lengths, raw materials.
- Locked: branch, finished item, expected delivery. The server ignores changes to them.
- The set of measurement points stays as captured at create.

## Code layout

Under `lib/features/tailoring/`:
- `domain/work_order.dart`: model and repository interface.
- `data/api_work_order_repository.dart`: orders plus the lookups. Read both `uomId`/`uom_id` styles, because `/uoms` and `/branches` answer in camelCase.
- `presentation/work_orders_page.dart`, `work_order_form_page.dart`, `work_order_detail_page.dart`, and a cubit for the form.

Also: register the tab in `lib/core/widgets/home_shell.dart` and update the indexes in `shell_links.dart`.

## Build order

1. S1, S2, S3 → verify: server integration tests for a new contact's ledger, the saved measurement link, and the history fields.
2. Model and repository → verify: tests with a fake HTTP adapter, as in `api_tailoring_repository_test.dart`.
3. Tab and list → verify: widget test for rows, filter, empty and error states; `dashboard_quick_links_test.dart` still passes.
4. New order → verify: widget test for required fields, prefill and the request body; create one order against a local server.
5. Detail, status and money → verify: widget test that each status shows only its allowed actions; on a local server, take an advance and see the amount due drop.
6. Edit → verify: widget test that locked fields are disabled and a cancelled or delivered order cannot be edited.

Each step is one commit. `flutter analyze` and `flutter test` run after each.

## Assumptions

- Windows desktop first; narrow screens only need to remain usable.
- English only for now, like the Reports and measurement screens.
- Orders are not separated by organization, the same as contacts and measurements on this server.

## Not included

- A screen to maintain an item's measurement points. Only items that already have points (the sample data has five) ask for measurements. Worth adding next if the shop makes other garments.
- Printing a job card or receipt, voiding an advance, and a screen for branch voucher numbering.
