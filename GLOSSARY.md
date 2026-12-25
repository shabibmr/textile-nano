# Tailoring

Language for a stitched garment: who makes it, what is measured, and which account is owed.

## Language

**Tailor**:
A person or shop that stitches a garment for a customer, recorded as a vendor contact.
_Avoid_: Employee, staff, worker

**Tailor ledger**:
The account that holds what the business owes a tailor.
_Avoid_: Payroll, salary

**Tailor work order**:
An agreement to stitch one finished item for one customer, assigned to one tailor.
_Avoid_: Work order, factory order, production order

**Finished item**:
The garment a tailor work order promises to the customer.
_Avoid_: Product, SKU

**Raw material**:
Cloth or trim listed on a tailor work order to make the finished item.
_Avoid_: Component, bill of materials

**Customer price**:
The amount the customer owes for the finished item on a tailor work order.
_Avoid_: Stitching rate, order total

**Stitching rate**:
The amount owed to the tailor for one tailor work order.
_Avoid_: Customer price, wage

**Advance**:
Money received from the customer toward one tailor work order.
_Avoid_: Payment voucher, deposit field

**Customer amount due**:
The customer price minus the advances linked to that tailor work order. It may be negative.
_Avoid_: Balance, credit

**Tailor amount due**:
The stitching rate minus the payments made to the tailor for that tailor work order. It may be negative.
_Avoid_: Balance, wage due

**Ledger statement**:
The vouchers for one ledger and the running balance, calculated when read.
_Avoid_: Stored balance

**Item property**:
A named variant attribute, such as color.
_Avoid_: Measurement point, measurement, property value

**Measurement point**:
A named place on an item where a length is taken, such as chest or sleeve.
_Avoid_: Size, item property, SKU property

**Measurement template**:
The set of measurement points defined for an item.
_Avoid_: Size chart

**Measurement**:
The length recorded against a measurement point for one customer on one tailor work order. It uses that point's current name.
_Avoid_: Size chart, template, copied name

**Started**:
Work on a tailor work order has begun.
_Avoid_: Completed, delivered

**Completed**:
Stitching is finished and the garment has not been handed over.
_Avoid_: Delivered, started

**Delivered**:
The finished item has been handed to the customer.
_Avoid_: Completed
