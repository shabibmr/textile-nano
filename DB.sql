-- =================================================================
-- COMPLETE ERP DATABASE SCHEMA
-- Consolidated: Optimized Single-Tenant + All Missing Extensions
-- =================================================================

SET FOREIGN_KEY_CHECKS = 0;

-- ==========================================
-- 1. SYSTEM, CONFIG & ACCESS CONTROL
-- ==========================================

CREATE TABLE IF NOT EXISTS fiscal_years (
    fiscal_year_id INT AUTO_INCREMENT PRIMARY KEY,
    year_name VARCHAR(20) NOT NULL, -- e.g., "FY 2024-25"
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active TINYINT(1) DEFAULT 1
);

CREATE TABLE IF NOT EXISTS voucher_config (
    voucher_type_id INT AUTO_INCREMENT PRIMARY KEY,
    voucher_name VARCHAR(50) NOT NULL, -- e.g., "Sales Invoice", "Receipt Note"
    short_code VARCHAR(10), -- e.g., "SINV"
    number_series_prefix VARCHAR(10),
    is_inventory_affecting TINYINT(1) DEFAULT 0,
    is_accounting_affecting TINYINT(1) DEFAULT 0,
    default_print_layout VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS user_groups (
    group_id INT AUTO_INCREMENT PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    created_by INT,
    modified_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    modified_by INT,
    is_active TINYINT(1) DEFAULT 1
);

CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    user_group_id INT,
    username VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    email VARCHAR(150),
    primary_phone VARCHAR(20),
    full_name VARCHAR(150),
    biometric_id VARCHAR(100),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_active TINYINT(1) DEFAULT 1,
    FOREIGN KEY (user_group_id) REFERENCES user_groups(group_id)
);

CREATE TABLE IF NOT EXISTS addresses (
    address_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    entity_type ENUM('Company', 'User', 'Contact', 'Godown') NOT NULL,
    entity_id INT NOT NULL,
    address_line_1 VARCHAR(255),
    address_line_2 VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    country VARCHAR(100),
    zip_code VARCHAR(20),
    is_default TINYINT(1) DEFAULT 0
);

-- ==========================================
-- 2. HR & PAYROLL MASTERS
-- ==========================================

CREATE TABLE IF NOT EXISTS departments (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL,
    head_employee_id INT
);

CREATE TABLE IF NOT EXISTS designations (
    designation_id INT AUTO_INCREMENT PRIMARY KEY,
    designation_name VARCHAR(100) NOT NULL,
    parent_designation_id INT,
    description TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT, 
    designation_id INT,
    department_id INT,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    employee_code VARCHAR(50) UNIQUE,
    date_of_joining DATE,
    contact_details VARCHAR(255),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_active TINYINT(1) DEFAULT 1,
    FOREIGN KEY (designation_id) REFERENCES designations(designation_id),
    FOREIGN KEY (department_id) REFERENCES departments(dept_id)
);

CREATE TABLE IF NOT EXISTS employee_salary_details (
    salary_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT,
    basic_pay DECIMAL(15,2),
    allowance_da DECIMAL(15,2),
    allowance_ta DECIMAL(15,2),
    effective_date DATE,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- ==========================================
-- 3. INVENTORY MASTERS
-- ==========================================

CREATE TABLE IF NOT EXISTS brands (
    brand_id INT AUTO_INCREMENT PRIMARY KEY,
    brand_name VARCHAR(100),
    manufacturer VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS item_categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100),
    parent_category_id INT
);

CREATE TABLE IF NOT EXISTS tax_masters (
    tax_id INT AUTO_INCREMENT PRIMARY KEY,
    tax_name VARCHAR(50), -- e.g., "GST 18%"
    total_rate DECIMAL(5,2), -- 18.00
    cgst_rate DECIMAL(5,2),
    sgst_rate DECIMAL(5,2),
    igst_rate DECIMAL(5,2),
    effective_from DATE
);

CREATE TABLE IF NOT EXISTS uom (
    uom_id INT AUTO_INCREMENT PRIMARY KEY,
    uom_name VARCHAR(50) NOT NULL,
    uom_symbol VARCHAR(20),
    decimal_points INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS uom_conversions (
    conversion_id INT AUTO_INCREMENT PRIMARY KEY,
    from_uom_id INT,
    to_uom_id INT,
    conversion_factor DECIMAL(15,6), 
    FOREIGN KEY (from_uom_id) REFERENCES uom(uom_id),
    FOREIGN KEY (to_uom_id) REFERENCES uom(uom_id)
);

CREATE TABLE IF NOT EXISTS inventory_groups (
    group_id INT AUTO_INCREMENT PRIMARY KEY,
    group_name VARCHAR(100),
    parent_group_id INT
);

CREATE TABLE IF NOT EXISTS godowns (
    godown_id INT AUTO_INCREMENT PRIMARY KEY,
    godown_name VARCHAR(100),
    location_name VARCHAR(100),
    is_production_unit TINYINT(1) DEFAULT 0,
    is_profit_centre TINYINT(1) DEFAULT 0
);

CREATE TABLE IF NOT EXISTS items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    item_name VARCHAR(200) NOT NULL,
    item_name_local VARCHAR(200),
    item_code VARCHAR(50) UNIQUE,
    sku_code VARCHAR(50),
    barcode VARCHAR(100),
    
    -- Foreign Keys
    group_id INT,
    category_id INT,
    brand_id INT,
    default_uom_id INT,
    tax_id INT,
    
    -- Specifications
    description TEXT,
    hsn_code VARCHAR(20),
    std_cost DECIMAL(15,2),
    default_price DECIMAL(15,2),
    reorder_level DECIMAL(15,2),
    shelf_life_days INT,
    warranty_days INT,
    weight DECIMAL(10,4),
    
    -- Flags
    is_sales_item TINYINT(1) DEFAULT 1,
    is_purchase_item TINYINT(1) DEFAULT 1,
    is_stock_monitored TINYINT(1) DEFAULT 1,
    is_batch_processed TINYINT(1) DEFAULT 0,
    is_serial_numbered TINYINT(1) DEFAULT 0,
    
    display_image_url VARCHAR(255),
    is_active TINYINT(1) DEFAULT 1,
    
    FOREIGN KEY (group_id) REFERENCES inventory_groups(group_id),
    FOREIGN KEY (tax_id) REFERENCES tax_masters(tax_id),
    FOREIGN KEY (default_uom_id) REFERENCES uom(uom_id)
);

CREATE TABLE IF NOT EXISTS sku_properties (
    prop_id INT AUTO_INCREMENT PRIMARY KEY,
    item_id INT NOT NULL,
    property_name VARCHAR(50),
    property_value VARCHAR(50),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

CREATE TABLE IF NOT EXISTS item_batches (
    batch_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    item_id INT NOT NULL,
    batch_no VARCHAR(50) NOT NULL,
    mfg_date DATE,
    expiry_date DATE,
    is_active TINYINT(1) DEFAULT 1,
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

CREATE TABLE IF NOT EXISTS bill_of_materials (
    bom_id INT AUTO_INCREMENT PRIMARY KEY,
    finished_item_id INT,
    raw_item_id INT,
    quantity DECIMAL(15,4),
    uom_id INT,
    FOREIGN KEY (finished_item_id) REFERENCES items(item_id),
    FOREIGN KEY (raw_item_id) REFERENCES items(item_id)
);

-- ==========================================
-- 4. ACCOUNTING & BUSINESS MASTERS
-- ==========================================

CREATE TABLE IF NOT EXISTS projects (
    project_id INT AUTO_INCREMENT PRIMARY KEY,
    project_name VARCHAR(100) NOT NULL,
    start_date DATE,
    end_date DATE,
    status ENUM('Active', 'Completed', 'OnHold') DEFAULT 'Active',
    description TEXT
);

CREATE TABLE IF NOT EXISTS cost_centers (
    cost_center_id INT AUTO_INCREMENT PRIMARY KEY,
    center_name VARCHAR(100) NOT NULL,
    code VARCHAR(20),
    parent_center_id INT 
);

CREATE TABLE IF NOT EXISTS sales_routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(100) NOT NULL,
    salesman_id INT, 
    description TEXT,
    is_active TINYINT(1) DEFAULT 1
);

CREATE TABLE IF NOT EXISTS account_groups (
    group_id INT AUTO_INCREMENT PRIMARY KEY,
    group_name VARCHAR(100), 
    parent_group_id INT,
    nature ENUM('Assets', 'Liabilities', 'Income', 'Expenses')
);

CREATE TABLE IF NOT EXISTS contacts (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    contact_name VARCHAR(150),
    contact_type ENUM('Customer', 'Vendor', 'Both') DEFAULT 'Customer',
    email VARCHAR(100),
    phone VARCHAR(20),
    gstin VARCHAR(20),
    credit_limit DECIMAL(15,2),
    price_list_id INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS ledgers (
    ledger_id INT AUTO_INCREMENT PRIMARY KEY,
    ledger_name VARCHAR(150) NOT NULL,
    group_id INT,
    contact_id INT NULL, 
    
    opening_balance_value DECIMAL(15,2) DEFAULT 0.00,
    opening_balance_type ENUM('Dr', 'Cr'),
    opening_balance_date DATE,
    
    is_bank_account TINYINT(1) DEFAULT 0,
    is_cash_account TINYINT(1) DEFAULT 0,
    
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_active TINYINT(1) DEFAULT 1,
    FOREIGN KEY (group_id) REFERENCES account_groups(group_id)
);

CREATE TABLE IF NOT EXISTS price_lists (
    price_list_id INT AUTO_INCREMENT PRIMARY KEY,
    price_list_name VARCHAR(100),
    valid_from DATE,
    valid_to DATE,
    currency VARCHAR(10) DEFAULT 'INR'
);

CREATE TABLE IF NOT EXISTS price_list_entries (
    entry_id INT AUTO_INCREMENT PRIMARY KEY,
    price_list_id INT,
    item_id INT,
    rate DECIMAL(15,2),
    min_quantity DECIMAL(15,2) DEFAULT 1,
    FOREIGN KEY (price_list_id) REFERENCES price_lists(price_list_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

-- ==========================================
-- 5. TRANSACTIONS (VOUCHERS)
-- ==========================================

CREATE TABLE IF NOT EXISTS vouchers (
    voucher_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    voucher_type_id INT NOT NULL, 
    fiscal_year_id INT NOT NULL, 
    voucher_no VARCHAR(50) NOT NULL,
    voucher_date DATE NOT NULL,
    
    ledger_id INT, 
    contact_id INT,
    
    godown_id INT,
    project_id INT,
    cost_center_id INT,
    
    currency VARCHAR(10) DEFAULT 'INR',
    currency_conv_rate DECIMAL(10,4) DEFAULT 1.0000,
    
    subtotal DECIMAL(15,2),
    discount_amount DECIMAL(15,2),
    tax_amount DECIMAL(15,2),
    round_off DECIMAL(10,2),
    grand_total DECIMAL(15,2),
    
    status ENUM('Draft', 'Approved', 'Cancelled') DEFAULT 'Draft',
    narration TEXT,
    
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    created_by INT,
    modified_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    modified_by INT,
    
    UNIQUE KEY unique_voucher_fy (voucher_type_id, fiscal_year_id, voucher_no),
    FOREIGN KEY (ledger_id) REFERENCES ledgers(ledger_id),
    FOREIGN KEY (voucher_type_id) REFERENCES voucher_config(voucher_type_id),
    FOREIGN KEY (fiscal_year_id) REFERENCES fiscal_years(fiscal_year_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id),
    FOREIGN KEY (cost_center_id) REFERENCES cost_centers(cost_center_id)
);

CREATE TABLE IF NOT EXISTS voucher_items (
    detail_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    voucher_id BIGINT,
    
    item_id INT,
    batch_id BIGINT, 
    godown_id INT,
    
    description TEXT,
    uom_id INT,
    quantity DECIMAL(15,4),
    
    rate DECIMAL(15,2),
    discount_percent DECIMAL(5,2),
    discount_amount DECIMAL(15,2),
    
    tax_id INT, 
    tax_percent DECIMAL(5,2),
    tax_amount DECIMAL(15,2),
    net_amount DECIMAL(15,2),
    
    FOREIGN KEY (voucher_id) REFERENCES vouchers(voucher_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(item_id),
    FOREIGN KEY (batch_id) REFERENCES item_batches(batch_id)
);

CREATE TABLE IF NOT EXISTS voucher_ledgers (
    detail_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    voucher_id BIGINT,
    ledger_id INT,
    amount DECIMAL(15,2),
    type ENUM('Dr', 'Cr') NOT NULL,
    narration VARCHAR(255),
    FOREIGN KEY (voucher_id) REFERENCES vouchers(voucher_id) ON DELETE CASCADE,
    FOREIGN KEY (ledger_id) REFERENCES ledgers(ledger_id)
);

CREATE TABLE IF NOT EXISTS voucher_shipping_details (
    shipping_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    voucher_id BIGINT NOT NULL,
    transporter_name VARCHAR(100),
    vehicle_no VARCHAR(20),
    lr_no VARCHAR(50), 
    lr_date DATE,
    destination_distance DECIMAL(10,2), 
    packed_by INT, 
    checked_by INT, 
    FOREIGN KEY (voucher_id) REFERENCES vouchers(voucher_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS voucher_payment_details (
    payment_detail_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    voucher_id BIGINT NOT NULL,
    payment_mode ENUM('Cash', 'Cheque', 'Bank Transfer', 'UPI', 'Card'),
    bank_name VARCHAR(100),
    instrument_no VARCHAR(50), 
    instrument_date DATE,
    FOREIGN KEY (voucher_id) REFERENCES vouchers(voucher_id) ON DELETE CASCADE
);

-- ==========================================
-- 6. HR TRANSACTIONS
-- ==========================================

CREATE TABLE IF NOT EXISTS attendance (
    attendance_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    attendance_date DATE NOT NULL,
    check_in_time DATETIME,
    check_out_time DATETIME,
    status ENUM('Present', 'Absent', 'HalfDay', 'Leave') DEFAULT 'Present',
    is_late_entry TINYINT(1) DEFAULT 0,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE IF NOT EXISTS leaves (
    leave_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    leave_type ENUM('Sick', 'Casual', 'Earned', 'Unpaid'),
    start_date DATE,
    end_date DATE,
    reason TEXT,
    status ENUM('Pending', 'Approved', 'Rejected') DEFAULT 'Pending',
    approved_by INT,
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

CREATE TABLE IF NOT EXISTS payroll_transactions (
    payroll_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT NOT NULL,
    month_year VARCHAR(7), -- e.g. "2024-05"
    generation_date DATE,
    basic_pay DECIMAL(15,2),
    hra DECIMAL(15,2),
    allowances DECIMAL(15,2),
    overtime_amount DECIMAL(15,2),
    pf_deduction DECIMAL(15,2),
    tax_deduction DECIMAL(15,2),
    loan_deduction DECIMAL(15,2),
    net_payable DECIMAL(15,2),
    payment_status ENUM('Pending', 'Paid') DEFAULT 'Pending',
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- ==========================================
-- 7. STOCK LEDGER & REPORTING
-- ==========================================

CREATE TABLE IF NOT EXISTS stock_ledger (
    entry_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    transaction_date DATE,
    voucher_id BIGINT,
    voucher_detail_id BIGINT, 
    
    item_id INT,
    godown_id INT,
    batch_id BIGINT,
    
    qty_in DECIMAL(15,4) DEFAULT 0,
    qty_out DECIMAL(15,4) DEFAULT 0,
    rate DECIMAL(15,2), 
    
    FOREIGN KEY (item_id) REFERENCES items(item_id),
    FOREIGN KEY (godown_id) REFERENCES godowns(godown_id),
    FOREIGN KEY (voucher_id) REFERENCES vouchers(voucher_id)
);

CREATE TABLE IF NOT EXISTS bill_wise_records (
    record_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    voucher_id BIGINT,
    ref_voucher_no VARCHAR(50), 
    ref_voucher_date DATE,
    amount DECIMAL(15,2),
    due_date DATE,
    FOREIGN KEY (voucher_id) REFERENCES vouchers(voucher_id)
);

SET FOREIGN_KEY_CHECKS = 1;