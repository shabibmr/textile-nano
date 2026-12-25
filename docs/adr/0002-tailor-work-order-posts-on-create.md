---
status: accepted
---

# A tailor work order posts on create

A tailor work order is a new document, not extra columns on the factory work order. Creating it posts a sales voucher for the customer price and a purchase voucher for the stitching rate. Edits before delivery rewrite those vouchers. Delivery does not post again. Cancelling the order cancels those two vouchers and leaves customer receipts in place. Amount due may be negative.

The branch comes from the caller. The active fiscal year and the voucher number are filled by the server. Posting on delivery was rejected because the sale and the tailor bill are recognized when the order exists, not when the garment is handed over. Extending the factory work order was rejected so a cutting order does not require a customer, a tailor, or measurements.
