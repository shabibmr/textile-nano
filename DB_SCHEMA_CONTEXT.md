# Database Schema Context - Textile ERP System

## Overview

This document provides a comprehensive reference for the Textile ERP database schema containing **50+ tables** organized into the following categories:

- **Master Data**: Inventory, Accounts, Employees, Users, Contacts
- **Transaction Vouchers**: Sales, Purchase, Delivery, Receipt, Credit/Debit Notes
- **Stock Management**: Stock Entries, Transfers, Journals, Wastage
- **Financial Vouchers**: Payment, Receipt, Journal, Contra, Bank
- **Supporting Tables**: UOM, Brands, BOMs, Price Lists, SKU, Routes

---

## Recommended Implementation Sequence

Entities are listed in dependency order - foundational entities with no dependencies first, followed by dependent entities. Implement in this sequence to avoid foreign key constraint issues.

### **Phase 0: Critical Foundation**

> [!WARNING]
> Company and Branch entities are **NOT defined in the provided schema** but are **required** as they are referenced throughout all transaction vouchers. Create these tables first.

1. **Company Details** - Create `Company` table ⚠️ NOT IN SCHEMA
   - Suggested fields: `company_id` (PK), `company_name`, `legal_name`, `address`, `gstin`, `pan`, `logo`, `fiscal_year_start`, `base_currency`
   
2. **Branch Details** - Create `Branch` table ⚠️ NOT IN SCHEMA
   - Suggested fields: `branch_id` (PK), `branch_name`, `branch_code`, `company_id` (FK → Company), `address`, `gstin`, `is_active`
   - Note: `branch_id` is referenced in all `*_Main` transaction tables

3. **User Groups** - `user_groups`

4. **Users** - `users` (requires: User Groups)

### **Phase 1: Foundation Masters** (No Dependencies)
These can be implemented in any order within the phase:

5. **Item Category** - `Item Category`
6. **Brands** - `Brands`
7. **Contacts** - `Contacts`
8. **Designation** (Base) - `Designation` (without parent hierarchy)
9. **Accounts Master** (Base) - `Accounts Master` (without parent hierarchy)
10. **Account Types** (Enum) - `Account_Types`
11. **Ledger Types** (Enum) - `Ledger_Type`

### **Phase 2: Core Masters** (Level 1 Dependencies)
Depend only on Phase 1 entities:

12. **Unit of Measurement** - `unit_of_measurement`
13. **Inventory Group** (Base) - `Inventory Group` (without parent hierarchy)
14. **SKU Properties** - `SKU Properties`
15. **Sku Master** - `Sku_Master`
16. **Godown** - `Godown`

### **Phase 3: Hierarchies & Ledgers** (Level 2 Dependencies)

17. **Designation** (Hierarchy) - Update `Designation.designation_parent` for hierarchy
18. **Accounts Master** (Hierarchy) - Update `Accounts Master.parent_account` for hierarchy
19. **Ledgers** - `Ledgers` (requires: Accounts Master)
20. **Inventory Group** (Hierarchy) - Update `Inventory Group.parent_group` for hierarchy

### **Phase 4: HR & Extended Masters**

21. **Employees** - `Employees`, `Emplyee_Salary_details` (requires: Designation, Accounts Master)
22. **Sales Routes** - `Sales Routes`
23. **Route Mapping** - `route_mapping` (requires: Sales Routes, Employees)

### **Phase 5: Inventory Items** (Critical Master)

24. **Inventory Items** - `Inventory Items` (requires: Inventory Group, Item Category, UOM, optionally Brands, Contacts)
25. **UOM Conversions** - `uom_conversions` (requires: UOM, Inventory Items)

### **Phase 6: Item Extensions**

26. **SKU Mapping** - `sku_mapping` (requires: Sku_Master, SKU Properties)
27. **Item SKU** - `item_sku` (requires: Inventory Items, Sku_Master)
28. **BOM** - `BOM` (requires: Inventory Items for both prod_item and raw_item)
29. **Production Route** - `Production_Route` (requires: Godown)

### **Phase 7: Pricing**

30. **Price Lists** - `Pricelists`, `Pricelist Entries` (requires: Inventory Items, UOM)

### **Phase 8: Opening Balances**

31. **Current Stock Entry** - `CURRENT_STOCK_ENTRY_Main`, `CURRENT_STOCK_ENTRY_Line_Items` (requires: ALL inventory masters, Godown, Users)
32. **Ledger Opening Balances** - Set `opening_balance_date` and `opening_balance_value` in `Ledgers`

---

### **Phase 9: Transactions - Sales Cycle**

All transactions require: Ledgers, Inventory Items, UOM, Users, Branch, and optionally Contacts, Godown

33. **Sales Order** - `SALES_ORDER_Main`, `SALES_ORDER_Line_Items`, `SALES_ORDER_Line_Ledgers`
34. **Sales Invoice** - `SALES_VOUCHER_Main`, `SALES_VOUCHER_Line_Items`, `SALES_VOUCHER_Line_Ledgers` ⚠️ Stock Impact
35. **Delivery Note** - `DELIVERY_NOTE_Main`, `DELIVERY_NOTE_Line_Items`, `DELIVERY_NOTE_Line_Ledgers` ⚠️ Stock Impact
36. **Credit Note** - `CREDIT_NOTE_Main`, `CREDIT_NOTE_Line_Items`, `CREDIT_NOTE_Line_Ledgers` ⚠️ Stock Impact

### **Phase 10: Transactions - Purchase Cycle**

37. **Purchase Order** - `PURCHASE_ORDER_Main`, `PURCHASE_ORDER_Line_Items`, `PURCHASE_ORDER_Line_Ledgers`
38. **Purchase Invoice** - `PURCHASE_VOUCHER_Main`, `PURCHASE_VOUCHER_Line_Items`, `PURCHASE_VOUCHER_Line_Ledgers` ⚠️ Stock Impact
39. **Receipt Note** - `RECEIPT_NOTE_Main`, `RECEIPT_NOTE_Line_Items`, `RECEIPT_NOTE_Line_Ledgers` ⚠️ Stock Impact
40. **Debit Note** - `DEBIT_NOTE_Main`, `DEBIT_NOTE_Line_Items`, `DEBIT_NOTE_Line_Ledgers` ⚠️ Stock Impact

### **Phase 11: Transactions - Financial Vouchers**

41. **Payment Voucher** - `PAYMENT_VOUCHER_Main`, `PAYMENT_VOUCHER_Line_Ledgers`
42. **Receipt Voucher** - `RECEIPT_VOUCHER_Main`, `RECEIPT_VOUCHER_Line_Ledgers`
43. **Journal Voucher** - `JOURNAL_REGISTER_Main`, `JOURNAL_REGISTER_Line_Ledgers`
44. **Bank Voucher (Contra)** - `CONTRA_VOUCHER_Main`, `CONTRA_VOUCHER_Line_Ledgers`

### **Phase 12: Transactions - Stock Management**

45. **Godown Transfer** - `GODOWN_TRANSFER_Main`, `GODOWN_TRANSFER_Line_Items` ⚠️ Stock Impact
46. **Stock Journal** - `STOCK_JOURNAL_Main`, `STOCK_JOURNAL_Line_Items` ⚠️ Stock Impact
47. **Wastage Entry** - `WASTAGE_ENTRIES_Main`, `WASTAGE_ENTRIES_Line_Items` ⚠️ Stock Impact
48. **Stock Issue Request** - `STOCK_ISSUE_REQUEST_Main`, `STOCK_ISSUE_REQUEST_Line_Items`

### **Phase 13: Transactions - Production & Others**

49. **Work Order** - `WORK_ORDER_Main`, `WORK_ORDER_Line_Items`
50. **Quotation** - `QUOTATIONS_Main`, `QUOTATIONS_Line_Items`, `QUOTATIONS_Line_Ledgers`
51. **Proforma Invoice** - `PROFORMA_Main`, `PROFORMA_Line_Items`, `PROFORMA_Line_Ledgers`

---

### **Implementation Notes**

> [!IMPORTANT]
> **Hierarchical Tables**: For self-referencing tables (Inventory Group, Accounts Master, Designation), implement base records first without parent relationships, then update parent references in a second pass.

> [!TIP]
> **Testing Strategy**: After each phase, verify foreign key constraints are satisfied before proceeding to the next phase.

> [!WARNING]
> **Stock Impact Transactions**: Marked with ⚠️ - These modify inventory levels. Implement stock validation logic before enabling these transactions.

> [!NOTE]
> **Parallel Implementation**: Within each phase, entities can be implemented in parallel or in any order unless they have intra-phase dependencies.

---

## Table Categories

### 1. Inventory Masters
- `Inventory Group` - Hierarchical item categorization
- `Inventory Items` - Main product/item master
- `Item Category` - Item classification
- `unit_of_measurement` - Base UOM definitions
- `uom_conversions` - Unit conversion ratios
- `Godown` - Warehouse/storage locations
- `Brands` - Brand master data
- `BOM` - Bill of Materials (production recipes)

### 2. SKU Management
- `Sku_Master` - SKU definitions
- `SKU Properties` - SKU property definitions
- `sku_mapping` - SKU to property mappings
- `item_sku` - Item to SKU relationships

### 3. Accounts & Ledgers
- `Accounts Master` - Hierarchical chart of accounts
- `Account_Types` - Account type enumeration (Assets, Liabilities, Equities, Income, Expense)
- `Ledgers` - Individual ledger accounts
- `Ledger_Type` - Ledger classifications (Customer, Vendor, Salary)

### 4. Human Resources
- `Employees` - Employee master data
- `Designation` - Job positions hierarchy
- `Emplyee_Salary_details` - Salary components (Basic, TA, DA)

### 5. Users & Security
- `users` - System users
- `user_groups` - User role groups

### 6. Customer/Vendor Management
- `Contacts` - Customers, vendors, and contacts
- `Pricelists` - Price list headers
- `Pricelist Entries` - Item-wise pricing

### 7. Sales Routes
- `Sales Routes` - Route definitions
- `route_mapping` - Employee-route-day assignments

### 8. Production
- `Production_Route` - Production routing
- `BOM` - Bill of Materials

---

## Transaction Vouchers

All transaction vouchers follow a consistent **Main-Line-Ledger** pattern:

### Sales Transactions
| Voucher Type | Main Table | Line Items | Ledger Entries | Purpose |
|-------------|------------|------------|----------------|---------|
| **Sales Order** | `SALES_ORDER_Main` | `SALES_ORDER_Line_Items` | `SALES_ORDER_Line_Ledgers` | Customer orders |
| **Sales Invoice** | `SALES_VOUCHER_Main` | `SALES_VOUCHER_Line_Items` | `SALES_VOUCHER_Line_Ledgers` | Sales billing |
| **Delivery Note** | `DELIVERY_NOTE_Main` | `DELIVERY_NOTE_Line_Items` | `DELIVERY_NOTE_Line_Ledgers` | Goods dispatch |
| **Quotation** | `QUOTATIONS_Main` | `QUOTATIONS_Line_Items` | `QUOTATIONS_Line_Ledgers` | Price quotes |
| **Proforma** | `PROFORMA_Main` | `PROFORMA_Line_Items` | `PROFORMA_Line_Ledgers` | Proforma invoices |

### Purchase Transactions
| Voucher Type | Main Table | Line Items | Ledger Entries | Purpose |
|-------------|------------|------------|----------------|---------|
| **Purchase Order** | `PURCHASE_ORDER_Main` | `PURCHASE_ORDER_Line_Items` | `PURCHASE_ORDER_Line_Ledgers` | Vendor orders |
| **Purchase Invoice** | `PURCHASE_VOUCHER_Main` | `PURCHASE_VOUCHER_Line_Items` | `PURCHASE_VOUCHER_Line_Ledgers` | Purchase billing |
| **Receipt Note** | `RECEIPT_NOTE_Main` | `RECEIPT_NOTE_Line_Items` | `RECEIPT_NOTE_Line_Ledgers` | Goods receipt |

### Adjustment Vouchers
| Voucher Type | Main Table | Line Items | Ledger Entries | Purpose |
|-------------|------------|------------|----------------|---------|
| **Credit Note** | `CREDIT_NOTE_Main` | `CREDIT_NOTE_Line_Items` | `CREDIT_NOTE_Line_Ledgers` | Sales returns/adjustments |
| **Debit Note** | `DEBIT_NOTE_Main` | `DEBIT_NOTE_Line_Items` | `DEBIT_NOTE_Line_Ledgers` | Purchase returns/adjustments |

### Financial Vouchers
| Voucher Type | Main Table | Ledger Entries | Purpose |
|-------------|------------|----------------|---------|
| **Payment Voucher** | `PAYMENT_VOUCHER_Main` | `PAYMENT_VOUCHER_Line_Ledgers` | Cash/bank payments |
| **Receipt Voucher** | `RECEIPT_VOUCHER_Main` | `RECEIPT_VOUCHER_Line_Ledgers` | Cash/bank receipts |
| **Journal Voucher** | `JOURNAL_REGISTER_Main` | `JOURNAL_REGISTER_Line_Ledgers` | Journal entries |
| **Contra Voucher** | `CONTRA_VOUCHER_Main` | `CONTRA_VOUCHER_Line_Ledgers` | Bank transfers |

### Stock Vouchers
| Voucher Type | Main Table | Line Items | Purpose |
|-------------|------------|------------|---------|
| **Current Stock Entry** | `CURRENT_STOCK_ENTRY_Main` | `CURRENT_STOCK_ENTRY_Line_Items` | Opening stock |
| **Stock Journal** | `STOCK_JOURNAL_Main` | `STOCK_JOURNAL_Line_Items` | Stock adjustments |
| **Godown Transfer** | `GODOWN_TRANSFER_Main` | `GODOWN_TRANSFER_Line_Items` | Inter-warehouse transfers |
| **Wastage Entry** | `WASTAGE_ENTRIES_Main` | `WASTAGE_ENTRIES_Line_Items` | Wastage/damage |
| **Stock Issue Request** | `STOCK_ISSUE_REQUEST_Main` | `STOCK_ISSUE_REQUEST_Line_Items` | Material requisition |
| **Work Order** | `WORK_ORDER_Main` | `WORK_ORDER_Line_Items` | Production work orders |

---

## Common Field Patterns

### Voucher Main Tables
All `*_Main` tables contain:
- `id` (PK) - Unique voucher ID
- `voucher_no` - Document number
- `voucher_date` - Transaction date
- `reference_no` - External reference
- `narration` - Description
- `created_by`, `created_on`, `modified_by`, `modified_on` - Audit trail
- `branch_id` - Branch reference
- `fiscal_year` - Accounting period
- `status` - Voucher status
- `is_cancelled` - Cancellation flag
- `ledger_id` (FK → Ledgers) - Party ledger
- `contact_id` (FK → Contacts) - Contact reference
- `total_amount`, `sub_total`, `tax_total`, `discount_total`, `round_off` - Amounts

### Line Item Tables  
All `*_Line_Items` tables contain:
- `id` (PK) - Line ID
- `main_id` (FK → Main table) - Parent voucher
- `item_id` (FK → Inventory Items) - Product reference
- `description` - Line description
- `uom_id` (FK → unit_of_measurement) - Unit
- `quantity` - Quantity
- `rate` - Unit price
- `gross_amount` - Line total before discount/tax
- `discount_percent`, `discount_amount` - Discounts
- `tax_id`, `tax_percent`, `tax_amount` - Tax details
- `net_amount` - Final line amount
- `godown_id` (FK → Godown) - Warehouse
- `batch_no` - Batch/lot number

### Ledger Entry Tables
All `*_Line_Ledgers` tables contain:
- `id` (PK) - Entry ID
- `main_id` (FK → Main table) - Parent voucher
- `ledger_id` (FK → Ledgers) - Ledger account
- `debit_amount` - Debit value
- `credit_amount` - Credit value
- `narration` - Entry description

---

## Key Relationships

```mermaid
graph TB
    IG[Inventory Group] -->|parent_group| IG
    II[Inventory Items] -->|Item_group| IG
    II -->|item_category| IC[Item Category]
    II -->|uom| UOM[unit_of_measurement]
    II -->|brand_id| BR[Brands]
    II -->|default_vendor| CONT[Contacts]
    
    AM[Accounts Master] -->|parent_account| AM
    LED[Ledgers] -->|accounts_group| AM
    
    EMP[Employees] -->|designation| DES[Designation]
    EMP -->|department| AM
    
    SO_M[SALES_ORDER_Main] -->|ledger_id| LED
    SO_M -->|contact_id| CONT
    SO_L[SALES_ORDER_Line_Items] -->|main_id| SO_M
    SO_L -->|item_id| II
    SO_L -->|uom_id| UOM
    SO_L -->|godown_id| GOD[Godown]
    
    BOM -->|prod_item| II
    BOM -->|raw_item| II
    
    PL[Pricelists] --> PLE[Pricelist Entries]
    PLE -->|item_id| II
```

---

## Transaction Impact Analysis

This section describes which supporting/detail tables are automatically affected when entities undergo changes (create, read, or update operations).

### **Inventory Changes Impact**

When **Inventory-related entities** are created, read, or updated, and inventory is **actually affected**, the following tables will be impacted (if records exist):

#### Tables Affected:
- ✅ **`TRANSACTION_ITEMS`** - Transaction-level inventory items
- ✅ **`BATCHES_MAIN`** - Batch/lot tracking records
- ✅ **`VOUCHER_EXPORT_MAPPING`** - Export document mapping (if applicable)
- ✅ **`ITEM_MAPPING`** - Item mapping configurations
- ✅ **`SHIPPING_DETAILS`** - Shipping/delivery information (if applicable)

> [!NOTE]
> Some tables like `SHIPPING_DETAILS` or `VOUCHER_EXPORT_MAPPING` may be empty for certain transactions (e.g., domestic sales without shipping, non-export vouchers). They are only affected when relevant records exist.

#### Example Scenarios:
- **Sales Invoice Created**: Updates `TRANSACTION_ITEMS`, creates/updates `BATCHES_MAIN`, may update `SHIPPING_DETAILS` if delivery info provided
- **Purchase Receipt Updated**: Modifies `TRANSACTION_ITEMS`, updates `BATCHES_MAIN` with new batch info
- **Stock Journal Entry**: Adjusts `TRANSACTION_ITEMS` and `BATCHES_MAIN` for the affected items

---

### **Accounting Changes Impact**

When **Accounts-related entities** are created, read, or updated, and accounts are **actually affected**, the following tables will be impacted (as appropriate):

#### Tables Affected:
- ✅ **`TRANSACTION_LEDGERS`** - Ledger transaction entries (debits/credits)
- ✅ **`BILL_TO_BILL_MAPPING`** - Bill-wise outstanding tracking (for party ledgers)
- ✅ **`PAYMENT_TRANSFER_DETAILS`** - Payment instrument details (if applicable)

> [!IMPORTANT]
> **`BILL_TO_BILL_MAPPING`** is primarily used for Customer and Vendor ledgers to track outstanding invoices and their settlements. It may not apply to all ledger types (e.g., expense ledgers, asset ledgers).

> [!NOTE]
> **`PAYMENT_TRANSFER_DETAILS`** is only affected when payment methods involve cheques, bank transfers, or other instruments requiring additional details.

#### Example Scenarios:
- **Sales Invoice Posted**: Creates entries in `TRANSACTION_LEDGERS` (customer debit, sales credit), adds to `BILL_TO_BILL_MAPPING` for the customer ledger
- **Payment Voucher Created**: Updates `TRANSACTION_LEDGERS` (cash/bank credit, party debit), updates `BILL_TO_BILL_MAPPING` to clear outstanding bills, creates `PAYMENT_TRANSFER_DETAILS` if payment is by cheque/transfer
- **Journal Entry**: Updates `TRANSACTION_LEDGERS` only (may not affect `BILL_TO_BILL_MAPPING` unless specifically allocating to bills)

---

### **Combined Impact (Inventory + Accounts)**

Many transactions affect **both** inventory and accounting tables simultaneously:

| Transaction Type | Inventory Tables | Accounting Tables |
|-----------------|------------------|-------------------|
| **Sales Invoice** | `TRANSACTION_ITEMS`, `BATCHES_MAIN`, `ITEM_MAPPING`, `SHIPPING_DETAILS` | `TRANSACTION_LEDGERS`, `BILL_TO_BILL_MAPPING` |
| **Purchase Invoice** | `TRANSACTION_ITEMS`, `BATCHES_MAIN`, `ITEM_MAPPING` | `TRANSACTION_LEDGERS`, `BILL_TO_BILL_MAPPING` |
| **Payment with Adjustment** | (None) | `TRANSACTION_LEDGERS`, `BILL_TO_BILL_MAPPING`, `PAYMENT_TRANSFER_DETAILS` |
| **Delivery Note (Export)** | `TRANSACTION_ITEMS`, `BATCHES_MAIN`, `VOUCHER_EXPORT_MAPPING`, `SHIPPING_DETAILS` | `TRANSACTION_LEDGERS` |

---

## Entity Implementation Guide

Below is the implementation mapping for each entity showing which tables need to be created/updated:

### **MASTERS**

#### 1. Inventory Item
**Tables to Update:**
- ✅ `Inventory Items` (Main table)
- ✅ `item_sku` (if SKU variants exist)
- ✅ `BOM` (if produced item)
- ✅ `uom_conversions` (if multiple UOMs)
- ✅ `Pricelist Entries` (if in price lists)

**Dependencies:**
- Must have: `Inventory Group`, `Item Category`, `unit_of_measurement`
- Optional: `Brands`, `Contacts` (default vendor), `Sku_Master`

---

#### 2. Inventory Group
**Tables to Update:**
- ✅ `Inventory Group` (Main table)

**Dependencies:**
- Optional: Self-referencing `parent_group` for hierarchy

---

#### 3. Unit of Measurement
**Tables to Update:**
- ✅ `unit_of_measurement` (Main table)
- ✅ `uom_conversions` (for conversion factors)

**Dependencies:**
- Must have: `Inventory Items` for item-specific conversions

---

#### 4. Item Category
**Tables to Update:**
- ✅ `Item Category` (Main table)

**Dependencies:**
- None

---

#### 5. Godown
**Tables to Update:**
- ✅ `Godown` (Main table)
- ✅ `Production_Route` (if production unit)

**Dependencies:**
- None

---

#### 6. Accounts Master
**Tables to Update:**
- ✅ `Accounts Master` (Main table)

**Dependencies:**
- Optional: Self-referencing `parent_account` for hierarchy
- Note: `account_type` references `Account_Types` enum

---

#### 7. Ledgers
**Tables to Update:**
- ✅ `Ledgers` (Main table)

**Dependencies:**
- Must have: `Accounts Master` (for accounts_group)
- Note: `ledger_type` references `Ledger_Type` enum

---

#### 8. Employees
**Tables to Update:**
- ✅ `Employees` (Main table)
- ✅ `Emplyee_Salary_details` (for compensation)
- ✅ `route_mapping` (if assigned to sales routes)

**Dependencies:**
- Must have: `Designation`, `Accounts Master` (for department)

---

#### 9. Users
**Tables to Update:**
- ✅ `users` (Main table)

**Dependencies:**
- Must have: `user_groups`

---

#### 10. User Groups
**Tables to Update:**
- ✅ `user_groups` (Main table)

**Dependencies:**
- None

---

#### 11. BOM
**Tables to Update:**
- ✅ `BOM` (Main table)

**Dependencies:**
- Must have: `Inventory Items` (both prod_item and raw_item)

---

#### 12. Brands
**Tables to Update:**
- ✅ `Brands` (Main table)

**Dependencies:**
- None

---

#### 13. Contacts
**Tables to Update:**
- ✅ `Contacts` (Main table)

**Dependencies:**
- None
- Note: Usually linked with customer/vendor ledgers

---

#### 14. Price Lists
**Tables to Update:**
- ✅ `Pricelists` (Header table)
- ✅ `Pricelist Entries` (Item-wise rates)

**Dependencies:**
- Must have: `Inventory Items`, `unit_of_measurement`

---

#### 15. SKU Properties
**Tables to Update:**
- ✅ `SKU Properties` (Main table)
- ✅ `Sku_Master` (SKU definitions)
- ✅ `sku_mapping` (Property-SKU mapping)
- ✅ `item_sku` (Item-SKU variants)

**Dependencies:**
- Must have: `Inventory Items` for linking variants

---

### **TRANSACTIONS**

#### 16. Sales Order
**Tables to Update:**
- ✅ `SALES_ORDER_Main` (Header)
- ✅ `SALES_ORDER_Line_Items` (Line items)
- ✅ `SALES_ORDER_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`

---

#### 17. Sales Invoice
**Tables to Update:**
- ✅ `SALES_VOUCHER_Main` (Header)
- ✅ `SALES_VOUCHER_Line_Items` (Line items)
- ✅ `SALES_VOUCHER_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`
- **Stock Impact**: Decreases stock in specified godown

---

#### 18. Delivery Note
**Tables to Update:**
- ✅ `DELIVERY_NOTE_Main` (Header)
- ✅ `DELIVERY_NOTE_Line_Items` (Line items)
- ✅ `DELIVERY_NOTE_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`
- **Stock Impact**: Decreases stock in specified godown

---

#### 19. Purchase Order
**Tables to Update:**
- ✅ `PURCHASE_ORDER_Main` (Header)
- ✅ `PURCHASE_ORDER_Line_Items` (Line items)
- ✅ `PURCHASE_ORDER_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`

---

#### 20. Purchase Invoice
**Tables to Update:**
- ✅ `PURCHASE_VOUCHER_Main` (Header)
- ✅ `PURCHASE_VOUCHER_Line_Items` (Line items)
- ✅ `PURCHASE_VOUCHER_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`
- **Stock Impact**: Increases stock in specified godown

---

#### 21. Receipt Note
**Tables to Update:**
- ✅ `RECEIPT_NOTE_Main` (Header)
- ✅ `RECEIPT_NOTE_Line_Items` (Line items)
- ✅ `RECEIPT_NOTE_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`
- **Stock Impact**: Increases stock in specified godown

---

#### 22. Credit Note
**Tables to Update:**
- ✅ `CREDIT_NOTE_Main` (Header)
- ✅ `CREDIT_NOTE_Line_Items` (Line items)
- ✅ `CREDIT_NOTE_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`
- **Stock Impact**: Increases stock (sales return scenario)

---

#### 23. Debit Note
**Tables to Update:**
- ✅ `DEBIT_NOTE_Main` (Header)
- ✅ `DEBIT_NOTE_Line_Items` (Line items)
- ✅ `DEBIT_NOTE_Line_Ledgers` (Accounting entries)

**Dependencies:**
- Must have: `Ledgers`, `Inventory Items`, `unit_of_measurement`, `users`
- Optional: `Contacts`, `Godown`
- **Stock Impact**: Decreases stock (purchase return scenario)

---

#### 24. Godown Transfer
**Tables to Update:**
- ✅ `GODOWN_TRANSFER_Main` (Header)
- ✅ `GODOWN_TRANSFER_Line_Items` (Line items)

**Dependencies:**
- Must have: `Godown` (from_godown_id, to_godown_id), `Inventory Items`, `unit_of_measurement`, `users`
- **Stock Impact**: Decreases stock in `from_godown`, increases in `to_godown`

---

#### 25. Current Stock Entry
**Tables to Update:**
- ✅ `CURRENT_STOCK_ENTRY_Main` (Header)
- ✅ `CURRENT_STOCK_ENTRY_Line_Items` (Line items)

**Dependencies:**
- Must have: `Inventory Items`, `unit_of_measurement`, `Godown`, `users`
- **Stock Impact**: Sets opening stock balances

---

#### 26. Stock Journal
**Tables to Update:**
- ✅ `STOCK_JOURNAL_Main` (Header)
- ✅ `STOCK_JOURNAL_Line_Items` (Line items)

**Dependencies:**
- Must have: `Inventory Items`, `unit_of_measurement`, `Godown`, `users`
- **Stock Impact**: Adjusts stock quantities (positive/negative)

---

#### 27. Payment Voucher
**Tables to Update:**
- ✅ `PAYMENT_VOUCHER_Main` (Header)
- ✅ `PAYMENT_VOUCHER_Line_Ledgers` (Ledger entries)

**Dependencies:**
- Must have: `Ledgers`, `users`
- Optional: `Contacts`
- Note: No line items, only ledger entries

---

#### 28. Receipt Voucher
**Tables to Update:**
- ✅ `RECEIPT_VOUCHER_Main` (Header)
- ✅ `RECEIPT_VOUCHER_Line_Ledgers` (Ledger entries)

**Dependencies:**
- Must have: `Ledgers`, `users`
- Optional: `Contacts`
- Note: No line items, only ledger entries

---

#### 29. Journal Voucher
**Tables to Update:**
- ✅ `JOURNAL_REGISTER_Main` (Header)
- ✅ `JOURNAL_REGISTER_Line_Ledgers` (Ledger entries)

**Dependencies:**
- Must have: `Ledgers`, `users`
- Note: No line items, only ledger entries

---

#### 30. Bank Voucher (Contra)
**Tables to Update:**
- ✅ `CONTRA_VOUCHER_Main` (Header)
- ✅ `CONTRA_VOUCHER_Line_Ledgers` (Ledger entries)

**Dependencies:**
- Must have: `Ledgers`, `users`
- Note: No line items, only ledger entries
- Usage: Bank-to-bank transfers, cash deposits

---

#### 31. Company Details
**Tables to Update:**
- ⚠️ **NOT DEFINED IN SCHEMA**
- Suggested table structure:
  ```sql
  Company:
    - company_id (PK)
    - company_name
    - legal_name
    - address
    - gstin
    - pan
    - logo
    - fiscal_year_start
    - base_currency
  ```

---

#### 32. Branch Details
**Tables to Update:**
- ⚠️ **NOT DEFINED IN SCHEMA**
- Note: `branch_id` is referenced in all main voucher tables but no `Branch` master exists
- Suggested table structure:
  ```sql
  Branch:
    - branch_id (PK)
    - branch_name
    - branch_code
    - company_id (FK → Company)
    - address
    - gstin
    - is_active
  ```

---

## Important Notes

### ⚠️ Missing Tables
The following entities are referenced but not defined in the schema:
1. **Company** - Required for multi-company setup
2. **Branch** - `branch_id` used throughout but table missing
3. **Currency** - `currency_id` referenced in vouchers
4. **Tax Master** - `tax_id` referenced in line items

### 🔄 Self-Referencing Tables
These tables support hierarchies:
- `Inventory Group` → `parent_group`
- `Accounts Master` → `parent_account`
- `Designation` → `designation_parent`

### 📊 Enum Tables
These are likely lookup/reference tables:
- `Account_Types` (Assets, Liabilities, Equities, Income, Expense)
- `Ledger_Type` (Customer, Vendor, Salary)

### 🔐 Audit Trail
All transaction `*_Main` tables include:
- `created_by`, `created_on` - Creation tracking
- `modified_by`, `modified_on` - Modification tracking
- `is_cancelled` - Soft delete flag

### 📦 Stock Impact Summary
| Transaction | Stock Effect |
|------------|--------------|
| Sales Invoice, Delivery Note, Debit Note | **Decrease** |
| Purchase Invoice, Receipt Note, Credit Note | **Increase** |
| Godown Transfer | **Transfer** (from → to) |
| Stock Journal | **Adjust** (±) |
| Current Stock Entry | **Initialize** |

---

## Schema Statistics
- **Total Tables**: 50+
- **Master Tables**: 15
- **Transaction Main Tables**: 18
- **Line Item Tables**: 16
- **Ledger Entry Tables**: 12
- **Supporting Tables**: 10+

---

## Reference CSV
Source: `Comprehensive_ERP_Schema.csv` (860 lines)

---

*Last Updated: 2026-01-08*
